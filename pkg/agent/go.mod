module va.ghe.com/software/LEAF/pkg/agent

go 1.25.0

require va.ghe.com/software/LEAF/pkg/form v0.0.0-20260304194100-125d6b3ce913

replace va.ghe.com/software/LEAF/pkg/form => ../form

require va.ghe.com/software/LEAF/pkg/form/query v0.0.0-20260304194100-125d6b3ce913

replace va.ghe.com/software/LEAF/pkg/form/query => ../form/query

require va.ghe.com/software/LEAF/pkg/portal/group v0.0.0-20260304194100-125d6b3ce913

replace va.ghe.com/software/LEAF/pkg/portal/group => ../portal/group

require va.ghe.com/software/LEAF/pkg/workflow v0.0.0-20260304194100-125d6b3ce913

replace va.ghe.com/software/LEAF/pkg/workflow => ../workflow

require github.com/microcosm-cc/bluemonday v1.0.27

require (
	github.com/aymerick/douceur v0.2.0 // indirect
	github.com/gorilla/css v1.0.1 // indirect
	golang.org/x/net v0.51.0 // indirect
)
