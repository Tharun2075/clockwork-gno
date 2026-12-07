package clockwork

import (
	"strconv"

	"gno.land/p/moul/txlink/v0"
	"gno.land/p/nt/markdown/sanitize/v0"
	"gno.land/p/nt/mux/v0"
	"gno.land/p/nt/ufmt/v0"

	cw "gno.land/p/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork"
)

// listLimit caps every list on a page.
const listLimit = 20

const footer = "\n---\n\nBuilt on [Gno.land](https://gno.land). " +
	"Code licensed under the [GNO Network General Public License v6](https://github.com/gnolang/gno/blob/master/LICENSE.md) " +
	"with its Strong Attribution terms.\n"

var router *mux.Router

func init() {
	router = mux.NewRouter()
	router.HandleFunc("", renderHome)
	router.HandleFunc("w/{id}", renderWorkflow)
	router.HandleFunc("i/{id}", renderInstance)
	router.SetNotFoundHandler(func(res *mux.ResponseWriter, req *mux.Request) {
		res.Write("# Not found\n\n[Back to the registry](:)\n" + footer)
	})
}

// Render serves "" (registry), "w/<id>" (workflow) and "i/<id>" (instance).
func Render(path string) string {
	return router.Render(path)
}

func renderHome(res *mux.ResponseWriter, req *mux.Request) {
	res.Write("# Clockwork\n\n")
	res.Write("Workflows as data: declare a state machine once, then run many instances of it on chain. " +
		"Every move is a compare-and-set on the instance version, so two people acting on the same view " +
		"cannot both win; the loser flags the instance for review by its owner.\n\n")

	res.Write(ufmt.Sprintf("## Workflows (%d)\n\n", workflows.Size()))
	workflows.ReverseIterateByOffset(0, listLimit, func(id string, v any) bool {
		wf := v.(*workflowRec)
		res.Write(ufmt.Sprintf("- [%s](:w/%s): %d states, %d transitions\n",
			sanitize.LinkTitle(wf.def.Name), id, len(wf.def.States), len(wf.def.Transitions)))
		return false
	})

	res.Write(ufmt.Sprintf("\n## Latest instances (%d)\n\n", instances.Size()))
	instances.ReverseIterateByOffset(0, listLimit, func(id string, v any) bool {
		res.Write(instanceLine(v.(*instanceRec)))
		return false
	})

	res.Write("\n## Declare your own\n\n")
	res.Write("[Create a workflow](" + txlink.NewLink("CreateWorkflow").
		AddArgs("name", "Review", "statesSpec", "draft, review, published*",
			"transitionsSpec", "submit: draft > review; publish: review > published @owner").URL() + ")" +
		": states are `id`, `id*` (terminal) or `id=Label`; transitions are `name: from > to @role` " +
		"with role owner, participant (default) or any.\n")
	res.Write(footer)
}

func renderWorkflow(res *mux.ResponseWriter, req *mux.Request) {
	id := req.GetVar("id")
	v := workflows.Get(id)
	if v == nil {
		res.Write("# Unknown workflow " + sanitize.InlineText(id) + "\n\n[Back to the registry](:)\n" + footer)
		return
	}
	wf := v.(*workflowRec)
	res.Write("# Workflow " + sanitize.InlineText(id) + "\n\n[Back to the registry](:)\n\n")
	res.Write(cw.RenderWorkflow(wf.def))
	res.Write("\nDeclared by " + sanitize.InlineText(wf.creator.String()) + "\n\n")
	res.Write("[Start an instance](" + txlink.NewLink("StartInstance").
		AddArgs("workflowID", id, "participantsCSV", "").URL() + ")\n\n")

	res.Write(ufmt.Sprintf("### Instances (%d)\n\n", wf.instances.Size()))
	wf.instances.ReverseIterateByOffset(0, listLimit, func(instID string, _ any) bool {
		if rec, ok := instances.Get(instID).(*instanceRec); ok {
			res.Write(instanceLine(rec))
		}
		return false
	})
	res.Write(footer)
}

func renderInstance(res *mux.ResponseWriter, req *mux.Request) {
	id := req.GetVar("id")
	v := instances.Get(id)
	if v == nil {
		res.Write("# Unknown instance " + sanitize.InlineText(id) + "\n\n[Back to the registry](:)\n" + footer)
		return
	}
	rec := v.(*instanceRec)
	wfv := workflows.Get(rec.inst.Workflow)
	if wfv == nil {
		res.Write("# Instance " + sanitize.InlineText(id) + "\n\nIts workflow is missing.\n" + footer)
		return
	}
	wf := wfv.(*workflowRec)
	res.Write("# Clockwork instance\n\n[Back to the registry](:) | [Workflow](:w/" + wf.def.ID + ")\n\n")
	res.Write(cw.RenderInstance(wf.def, rec.inst, ""))
	res.Write(footer)
}

func instanceLine(rec *instanceRec) string {
	flag := ""
	if rec.inst.NeedsReview {
		flag = " (needs review)"
	}
	name := rec.inst.Workflow
	if v := workflows.Get(rec.inst.Workflow); v != nil {
		name = v.(*workflowRec).def.Name
	}
	return "- [" + rec.inst.ID + "](:i/" + rec.inst.ID + "): " + sanitize.InlineText(name) +
		", state **" + sanitize.InlineText(rec.inst.State) + "**, v" +
		strconv.Itoa(int(rec.inst.Version)) + flag + "\n"
}
