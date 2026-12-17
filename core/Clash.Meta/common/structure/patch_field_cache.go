package structure

import (
	"reflect"
	"strings"
	"sync"
)

type cachedField struct {
	name      string
	anonymous bool
	squash    bool
	remain    bool
	omitempty bool
	skip      bool
	key       string
	keyValue  reflect.Value
}

type cachedFieldsKey struct {
	tagName string
	typ     reflect.Type
}

var cachedFieldsMap sync.Map

func cachedFields(tagName string, typ reflect.Type) []cachedField {
	cacheKey := cachedFieldsKey{tagName: tagName, typ: typ}
	if cached, ok := cachedFieldsMap.Load(cacheKey); ok {
		return cached.([]cachedField)
	}
	fields := make([]cachedField, typ.NumField())
	for i := range fields {
		structField := typ.Field(i)
		tagParts := strings.Split(structField.Tag.Get(tagName), ",")
		field := &fields[i]
		field.name = structField.Name
		field.anonymous = structField.Anonymous
		for _, tag := range tagParts[1:] {
			if tag == "squash" {
				field.squash = true
				break
			}
			if tag == "remain" {
				field.remain = true
				break
			}
		}
		for _, tag := range tagParts[1:] {
			if tag == "omitempty" {
				field.omitempty = true
			}
		}
		field.skip = tagParts[0] == "-"
		field.key = structField.Name
		if tagParts[0] != "" {
			field.key = tagParts[0]
		}
		field.keyValue = reflect.ValueOf(field.key)
	}
	cached, _ := cachedFieldsMap.LoadOrStore(cacheKey, fields)
	return cached.([]cachedField)
}
