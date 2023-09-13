package lib

import (
	"bytes"
	"encoding/json"
	"fmt"
	"strings"
)

type Json2CSV struct {
}

type OutputData struct {
	Header []string
	Data   [][]string
}

func (j Json2CSV) Process(r []byte) (*OutputData, error) {
	var jsonData []map[string]interface{}
	err := json.Unmarshal(r, &jsonData)
	if err != nil {
		fmt.Println("Failed to unmarshal JSON,", err)
		return nil, fmt.Errorf("failed to unmarshal JSON, %v", err)
	}

	data := make([][]string, 0, len(jsonData))
	header := make(map[string]int, 0)
	for _, record := range jsonData {
		columns := make([]string, len(header))
		for key, value := range record {
			//if key in header
			if value == nil {
				value = ""
			}
			if _, ok := header[key]; ok {
				columns[header[key]] = fmt.Sprint(value)
			} else {
				header[key] = len(header)
				columns = append(columns, fmt.Sprintf("%v", value))
			}
		}
		data = append(data, columns)
	}
	heads := make([]string, len(header))
	for key, value := range header {
		heads[value] = key
	}
	return &OutputData{
		Header: heads,
		Data:   data,
	}, nil
}

func (o OutputData) GetCSV() []byte {
	buffer := new(bytes.Buffer)
	buffer.WriteString(strings.Join(o.Header, ","))
	buffer.WriteString("\n")
	for _, record := range o.Data {
		cache := strings.Join(record, ",")
		cache = fmt.Sprintf("%s%s\n", cache, strings.Repeat(",", len(o.Header)-len(record)))
		buffer.WriteString(cache)
	}
	return buffer.Bytes()
}
