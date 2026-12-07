package clockwork

import (
	"strconv"
	"strings"

	"gno.land/p/moul/txlink/v0"
	"gno.land/p/nt/markdown/sanitize/v0"
	"gno.land/p/nt/ufmt/v0"
)

// RenderWorkflow returns a Markdown view of a workflow: its states and its
// transitions. Every user-supplied string is sanitised here, once.
func RenderWorkflow(w Workflow) string {
	var b strings.Builder
	b.WriteString("## " + sanitize.InlineText(w.Name) + "\n\n")
	b.WriteString("Initial state: **" + sanitize.InlineText(w.Initial) + "**\n\n")

	b.WriteString("| state | label | terminal |\n|---|---|---|\n")
	for _, s := range w.States {
		b.WriteString(ufmt.Sprintf("| %s | %s | %s |\n",
			sanitize.TableCell(s.ID), sanitize.TableCell(s.Label), yesNo(s.Terminal)))
	}

	b.WriteString("\n| transition | from | to | role | guard |\n|---|---|---|---|---|\n")
	for _, t := range w.Transitions {
		b.WriteString(ufmt.Sprintf("| %s | %s | %s | %s | %s |\n",
			sanitize.TableCell(t.Name), sanitize.TableCell(t.From), sanitize.TableCell(t.To),
			sanitize.TableCell(t.Role), yesNo(t.Guard != nil)))
	}
	return b.String()
}

// RenderInstance returns a Markdown view of one instance: its current state,
// the transitions that may fire next (as gnoweb transaction links), and its
// event log. realmPath names the realm whose Transition and Resolve functions
// the links call (for example "gno.land/r/me/clockwork"); "" means the realm
// that is rendering.
func RenderInstance(w Workflow, in Instance, realmPath string) string {
	var b strings.Builder
	rlm := txlink.Realm(realmPath)
	version := strconv.Itoa(int(in.Version))

	b.WriteString("## Instance " + sanitize.InlineText(in.ID) + "\n\n")
	label := in.State
	if s, ok := w.StateByID(in.State); ok {
		label = s.Label
	}
	b.WriteString(ufmt.Sprintf("Workflow: **%s** | State: **%s** | Version: **%s**\n\n",
		sanitize.InlineText(w.Name), sanitize.InlineText(label), version))
	b.WriteString("Owner: " + sanitize.InlineText(in.Owner.String()) + "\n\n")
	if len(in.Participants) > 0 {
		var ps []string
		for _, p := range in.Participants {
			ps = append(ps, sanitize.InlineText(p.String()))
		}
		b.WriteString("Participants: " + strings.Join(ps, ", ") + "\n\n")
	}

	switch {
	case in.NeedsReview:
		b.WriteString("**Needs review.** A transition arrived with a stale version. " +
			"Only the owner can move this instance now, by picking a branch:\n\n")
		b.WriteString(ufmt.Sprintf("- [stay in %s](%s)\n", sanitize.LinkTitle(in.State),
			rlm.NewLink("Resolve").AddArgs("instanceID", in.ID, "branch", "", "expectedVersion", version).URL()))
		for _, t := range w.Next(in) {
			b.WriteString(ufmt.Sprintf("- [%s to %s](%s)\n", sanitize.LinkTitle(t.Name), sanitize.LinkTitle(t.To),
				rlm.NewLink("Resolve").AddArgs("instanceID", in.ID, "branch", t.Name, "expectedVersion", version).URL()))
		}
	case w.IsTerminal(in):
		b.WriteString("This instance is finished.\n")
	default:
		b.WriteString("Next:\n\n")
		for _, t := range w.Next(in) {
			b.WriteString(ufmt.Sprintf("- [%s](%s) to %s (role: %s)\n", sanitize.LinkTitle(t.Name),
				rlm.NewLink("Transition").AddArgs("instanceID", in.ID, "name", t.Name, "expectedVersion", version).URL(),
				sanitize.InlineText(t.To), sanitize.InlineText(t.Role)))
		}
	}

	b.WriteString("\n### Log\n\n| v | event | transition | from | to | caller | height |\n|---|---|---|---|---|---|---|\n")
	for _, e := range in.Log {
		b.WriteString(ufmt.Sprintf("| %d | %s | %s | %s | %s | %s | %d |\n",
			int(e.Version), sanitize.TableCell(e.Kind), sanitize.TableCell(e.Transition),
			sanitize.TableCell(e.From), sanitize.TableCell(e.To),
			sanitize.TableCell(e.Caller.String()), e.Height))
	}
	return b.String()
}

func yesNo(v bool) string {
	if v {
		return "yes"
	}
	return "no"
}
