module leaf-agent

go 1.26.5

require va.ghe.com/software/LEAF/pkg/form v0.0.0-20260304194100-125d6b3ce913 // indirect

replace va.ghe.com/software/LEAF/pkg/form => ../pkg/form

require va.ghe.com/software/LEAF/pkg/form/query v0.0.0-20260304194100-125d6b3ce913 // indirect

replace va.ghe.com/software/LEAF/pkg/form/query => ../pkg/form/query

require va.ghe.com/software/LEAF/pkg/portal/group v0.0.0-20260304194100-125d6b3ce913 // indirect

replace va.ghe.com/software/LEAF/pkg/portal/group => ../pkg/portal/group

require va.ghe.com/software/LEAF/pkg/agent v0.0.0-20260304194100-125d6b3ce913

replace va.ghe.com/software/LEAF/pkg/agent => ../pkg/agent

require (
	github.com/aymerick/douceur v0.2.0 // indirect
	va.ghe.com/software/LEAF/pkg/workflow v0.0.0-20260304194100-125d6b3ce913 // indirect
	github.com/gorilla/css v1.0.1 // indirect
	github.com/microcosm-cc/bluemonday v1.0.27 // indirect
	golang.org/x/net v0.51.0 // indirect
)

replace va.ghe.com/software/LEAF/pkg/workflow => ../pkg/workflow
