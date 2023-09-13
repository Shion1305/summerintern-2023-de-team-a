package lib

import (
	"github.com/stretchr/testify/assert"
	"testing"
)

func TestJson2CSV_Process(t *testing.T) {
	p := Json2CSV{}
	process, err := p.Process([]byte(`[{"a":1,"b":null},{"a":3,"b":4}]`))
	assert.Nil(t, err)
	assert.Equal(t, process.Header, []string{"a", "b"})
	assert.Equal(t, process.Data, [][]string{{"1", ""}, {"3", "4"}})
}

func TestOutputData_GetCSV(t *testing.T) {
	o := OutputData{
		Header: []string{"a", "b", "c"},
		Data:   [][]string{{"1", "2"}, {"3", "4", "5"}, {"6"}},
	}
	assert.Equal(t, string(o.GetCSV()), "a,b,c\n1,2,\n3,4,5\n6,,\n")
}
