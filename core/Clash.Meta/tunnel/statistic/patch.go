package statistic

type RequestNotify func(c Tracker)

var DefaultRequestNotify RequestNotify

func (m *Manager) TotalTraffic(onlyProxy bool) (up, down int64) {
	if onlyProxy {
		return m.proxyUploadTotal.Load(), m.proxyDownloadTotal.Load()
	}
	return m.uploadTotal.Load(), m.downloadTotal.Load()
}

func (m *Manager) NowTraffic(onlyProxy bool) (up, down int64) {
	if onlyProxy {
		return m.proxyUploadBlip.Load(), m.proxyDownloadBlip.Load()
	}
	return m.uploadBlip.Load(), m.downloadBlip.Load()
}

func (ut *udpTracker) RecordDownloaded(download int64) {
	if download <= 0 {
		return
	}
	if ut.pushToManager {
		ut.manager.PushDownloaded(ut.IsDirect, download)
	}
	ut.DownloadTotal.Add(download)
}

func (ut *udpTracker) RecordUploaded(upload int64) {
	if upload <= 0 {
		return
	}
	if ut.pushToManager {
		ut.manager.PushUploaded(ut.IsDirect, upload)
	}
	ut.UploadTotal.Add(upload)
}
