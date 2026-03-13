package agent

import (
	"fmt"
	"log"
	"strconv"
	"strings"

	"github.com/department-of-veterans-affairs/LEAF/pkg/form/query"

	"github.com/microcosm-cc/bluemonday"
)

type UpdateTitleLLMLabelPayload struct {
	ReadIndicatorIDs []int  `json:"readIndicatorIDs"`
	Context          string `json:"context,omitempty"`
}

// updateTitleLLMLabel updates a record's title with a short < 50 character
// label for the data within ReadIndicatorIDs.
func (a Agent) updateTitleLLMLabel(task *Task, payload UpdateTitleLLMLabelPayload) {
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
		task.HandleError(0, "updateTitleLLMLabel:", err)
		return
	}

	// Exit early if no records match the query
	if len(records) == 0 {
		return
	}

	indicators, err := a.GetIndicatorMap(task.SiteURL)
	if err != nil {
		task.HandleError(0, "updateTitleLLMLabel:", err)
		return
	}

	payload.Context = strings.TrimSpace(payload.Context)
	if payload.Context != "" {
		payload.Context += "\n\n"
	}

	for recordID, record := range records {
		// Only process records within the current set
		if _, exists := task.Records[recordID]; !exists {
			continue
		}

		// Get response from LLM
		fieldContext := ""
		inputLength := 0
		for _, indicatorID := range payload.ReadIndicatorIDs {
			iiD := strconv.Itoa(indicatorID)
			if strings.TrimSpace(record.S1["id"+iiD]) != "" {
				fieldContext += "\n\n\"" + indicators[indicatorID].Name + "\": " + record.S1["id"+iiD]
				inputLength += len(record.S1["id"+iiD])
			}
		}
		fieldContext = strings.TrimSpace(fieldContext)

		prompt := Message{
			Role:    "user",
			Content: payload.Context + "Consider a label for the following text. The label must be under 50 characters.",
		}

		model := Message{
			Role:    "model",
			Content: "What's the text?",
		}

		input := Message{
			Role:    "user",
			Content: "# Text\n" + strings.TrimSpace(fieldContext),
		}

		// Skip record if input is empty
		if inputLength == 0 {
			continue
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
			task.HandleError(0, "updateTitleLLMLabel:", fmt.Errorf("could not reach LLM server, automatically retrying"))
			log.Println(err)
			return
		}

		cleanResponse := strings.Trim(llmResponse.Choices[0].Message.Content, " \n.")
		scrubber := bluemonday.StrictPolicy()
		cleanResponse = scrubber.Sanitize(cleanResponse)

		if len(llmResponse.Choices[0].Message.Content) > 50 {
			task.HandleError(recordID, "updateTitleLLMLabel:", fmt.Errorf(ERROR_LLM_CONSTRAINT+": exceeds 50 characters: %v", cleanResponse))
			return
		}

		err = a.UpdateTitle(task.SiteURL, recordID, cleanResponse)
		if err != nil {
			task.HandleError(0, "updateTitleLLMLabel:", fmt.Errorf("%w TaskID: %v RecordID: %v", err, task.TaskID, recordID))
		}

	}
}
