//go:build !cgo

package main

import (
	"encoding/binary"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net"
	"os"
	"strconv"
	"sync"
	"time"

	"github.com/metacubex/mihomo/tunnel/statistic"
)

var (
	conn   net.Conn
	connMu sync.Mutex

	requestQueueMu      sync.Mutex
	requestQueue        []*statistic.TrackerInfo
	requestQueueRunning bool
)

func (result ActionResult) send() {
	data, err := result.Json()
	if err != nil {
		return
	}
	send(data)
}

func sendMessage(message Message) {
	result := ActionResult{
		Method: messageMethod,
		Data:   message,
	}
	result.send()
}

func sendRequestMessage(info *statistic.TrackerInfo) {
	requestQueueMu.Lock()
	if len(requestQueue) >= maxRequestHistory {
		requestQueueMu.Unlock()
		return
	}
	requestQueue = append(requestQueue, info)
	if requestQueueRunning {
		requestQueueMu.Unlock()
		return
	}
	requestQueueRunning = true
	requestQueueMu.Unlock()
	go drainRequestQueue()
}

func drainRequestQueue() {
	for {
		requestQueueMu.Lock()
		batch := requestQueue
		requestQueue = nil
		if len(batch) == 0 {
			requestQueueRunning = false
			requestQueueMu.Unlock()
			return
		}
		requestQueueMu.Unlock()
		for _, info := range batch {
			sendMessage(Message{
				Type: RequestMessage,
				Data: info,
			})
		}
	}
}

func writeFrame(w io.Writer, data []byte) error {
	var length [4]byte
	binary.LittleEndian.PutUint32(length[:], uint32(len(data)))
	buffers := net.Buffers{length[:], data}
	_, err := buffers.WriteTo(w)
	return err
}

const maxFrameLength = 256 * 1024 * 1024

func readFrame(r io.Reader) ([]byte, error) {
	lenBuf := make([]byte, 4)
	if _, err := io.ReadFull(r, lenBuf); err != nil {
		return nil, err
	}
	length := binary.LittleEndian.Uint32(lenBuf)

	if length > maxFrameLength {
		return nil, fmt.Errorf("frame too large: %d", length)
	}

	data := make([]byte, length)
	if _, err := io.ReadFull(r, data); err != nil {
		return nil, err
	}
	return data, nil
}

func send(data []byte) {
	if conn == nil {
		return
	}
	connMu.Lock()
	defer connMu.Unlock()
	if err := writeFrame(conn, data); err != nil {
		logError("send error: %v", err)
	}
}

func startServer(arg string) {
	_, err := strconv.Atoi(arg)

	if err != nil {
		conn, err = net.Dial("unix", arg)
	} else {
		conn, err = net.Dial("tcp", fmt.Sprintf("127.0.0.1:%s", arg))
	}
	if err != nil {
		panic(err.Error())
	}

	defer func() {
		_ = conn.Close()
	}()

	for {
		data, err := readFrame(conn)
		if err != nil {
			if err != io.EOF {
				logError("read error: %v", err)
			}
			return
		}

		var action = &Action{}
		if err = json.Unmarshal(data, action); err != nil {
			logError("unmarshal error: %v", err)
			continue
		}

		result := ActionResult{
			Id:     action.Id,
			Method: action.Method,
		}

		if action.Method == shutdownMethod {
			time.AfterFunc(5*time.Second, func() {
				os.Exit(0)
			})
		}

		dispatchAction(action, result)
	}
}

func nextHandle(action *Action, result ActionResult) bool {
	return false
}

func logError(format string, v ...interface{}) {
	log.Printf(format, v...)
}
