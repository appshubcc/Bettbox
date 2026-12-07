package route

var StateChangedCallback func()

func notifyStateChanged() {
	if StateChangedCallback != nil {
		go StateChangedCallback()
	}
}
