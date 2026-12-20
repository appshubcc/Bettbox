//go:build cgo

package main

/*
#include <stdlib.h>
*/
import "C"
import (
	bridge "core/dart-bridge"
	"core/profile"
	"encoding/json"
	"unsafe"

	"github.com/metacubex/mihomo/tunnel/statistic"
)

var messagePort int64 = -1

//export initNativeApiBridge
func initNativeApiBridge(api unsafe.Pointer) {
	bridge.InitDartApi(api)
}

//export attachMessagePort
func attachMessagePort(mPort C.longlong) {
	messagePort = int64(mPort)
}

//export getTraffic
func getTraffic() *C.char {
	return C.CString(handleGetTraffic())
}

//export getTotalTraffic
func getTotalTraffic() *C.char {
	return C.CString(handleGetTotalTraffic())
}

//export freeCString
func freeCString(s *C.char) {
	C.free(unsafe.Pointer(s))
}

func (result ActionResult) send() {
	data, err := result.Json()
	if err != nil {
		return
	}
	bridge.SendToPort(result.Port, unsafe.String(unsafe.SliceData(data), len(data)))
}

//export invokeAction
func invokeAction(paramsChar *C.char, port C.longlong) {
	params := C.GoString(paramsChar)
	i := int64(port)
	var action = &Action{}
	err := json.Unmarshal([]byte(params), action)
	if err != nil {
		bridge.SendToPort(i, err.Error())
		return
	}
	result := ActionResult{
		Id:     action.Id,
		Method: action.Method,
		Port:   i,
	}
	dispatchAction(action, result)
}

func sendMessage(message Message) {
	if messagePort == -1 {
		return
	}
	result := ActionResult{
		Method: messageMethod,
		Port:   messagePort,
		Data:   message,
	}
	result.send()
}

func sendRequestMessage(info *statistic.TrackerInfo) {
	sendMessage(Message{
		Type: RequestMessage,
		Data: info,
	})
}

//export getConfig
func getConfig(s *C.char) *C.char {
	paramsString := C.GoString(s)
	var params profile.GetConfigParams
	err := json.Unmarshal([]byte(paramsString), &params)
	if err != nil {
		params.Path = paramsString
	}
	config, err := profile.HandleGetConfig(&params)
	if err != nil {
		return C.CString("")
	}
	marshal, err := json.Marshal(config)
	if err != nil {
		return C.CString("")
	}
	return C.CString(string(marshal))
}

//export startListener
func startListener() {
	defer func() {
		_ = recover()
	}()
	handleStartListener()
}

//export stopListener
func stopListener() {
	defer func() {
		_ = recover()
	}()
	handleStopListener()
}

//export suspend
func suspend(suspended C.int) {
	defer func() {
		_ = recover()
	}()
	handleSuspend(int(suspended))
}
