package agent

import (
	"errors"
	"fmt"
	"log"
	"strconv"
	"strings"

	"github.com/department-of-veterans-affairs/LEAF/pkg/form/query"
)

type RouteLLMPayload struct {
	ReadIndicatorIDs []int  `json:"readIndicatorIDs"`
	Context          string `json:"context"`
}

// routeLLM executes an action based on the LLM's response, using context from data fields
// matching payload.ReadIndicatorIDs. The available actions are automatically retrieved during runtime.
// To help enforce human decision-making responsibilities, the LLM is not allowed to apply
// approve/disapprove/deny actions.
func (a Agent) routeLLM(task *Task, payload RouteLLMPayload) {
	// Initialize query. At minimum it should only return records that match the stepID
	query := query.Query{
		Terms: []query.Term{
			{
				ID:       "stepID",
				Operator: "=",
				Match:    task.StepID,
			},
		},
		GetData: payload.ReadIndicatorIDs,
	}

	records, err := a.FormQuery(task.SiteURL, query, "&x-filterData=")
	if err != nil {
		task.HandleError(0, "routeLLM:", err)
	}

	// Exit early if no records match the query
	if len(records) == 0 {
		return
	}

	// Setup LLM prompt
	actions, err := a.GetActions(task.SiteURL, task.StepID)
	if err != nil {
		task.HandleError(0, "routeLLM:", err)
		return
	}

	var choices string
	for _, action := range actions {
		choices += "- " + action.ActionText + "\n"

		// Do not allow approve/disapprove/deny actions
		if action.ActionType == "approve" || action.ActionType == "disapprove" || action.ActionType == "deny" {
			task.HandleError(0, "routeLLM:", errors.New("LLM routing does not support approve/disapprove/deny actions"))
			return
		}
	}
	choices = strings.Trim(choices, "\n")

	indicators, err := a.GetIndicatorMap(task.SiteURL)
	if err != nil {
		task.HandleError(0, "routeLLM:", err)
		return
	}

	payload.Context = strings.TrimSpace(payload.Context)
	if payload.Context != "" {
		payload.Context += "\n"
	}

	for recordID, record := range records {
		// Only process records within the current set
		if _, exists := task.Records[recordID]; !exists {
			continue
		}

		fieldContext := ""
		for _, indicatorID := range payload.ReadIndicatorIDs {
			iiD := strconv.Itoa(indicatorID)
			if strings.TrimSpace(record.S1["id"+iiD]) != "" {
				fieldContext += indicators[indicatorID].Name + ": " + record.S1["id"+iiD] + "\n\n"
			}
		}
		fieldContext = strings.TrimSpace(fieldContext)

		prompt := Message{
			Role: "user",
			Content: payload.Context + "Categorize the following answer. Consider the best option and respond with either:\n" +
				choices,
		}

		model := Message{
			Role:    "model",
			Content: "What's the answer?",
		}

		input := Message{
			Role:    "user",
			Content: strings.TrimSpace(fieldContext),
		}

		config := Completions{
			Model: "gemma-3-4b-it-qat-q4_0",
			Messages: []Message{
				prompt, model, input,
			},
			MaxCompletionTokens: 50,
		}

		llmResponse, err := a.GetLLMResponse(config)
		if err != nil {
			task.HandleError(0, "routeLLM:", fmt.Errorf("could not reach LLM server, automatically retrying"))
			log.Println(err)
			return
		}

		cleanResponse := strings.Trim(llmResponse.Choices[0].Message.Content, " \n")

		// Restrict output to predefined list
		approvedActionType := ""
		for _, v := range actions {
			if v.ActionText == cleanResponse {
				approvedActionType = v.ActionType
				break
			}
		}

		if approvedActionType != "" {
			err = a.TakeAction(task.SiteURL, recordID, task.StepID, approvedActionType, "")
			if err != nil {
				task.HandleError(recordID, "routeLLM:", err)
			}
		} else {
			task.HandleError(recordID, "routeLLM:", fmt.Errorf(ERROR_LLM_CONSTRAINT+": invalid action '%v' TaskID: %v RecordID: %v", llmResponse.Choices[0].Message.Content, task.TaskID, recordID))
		}
	}
}
