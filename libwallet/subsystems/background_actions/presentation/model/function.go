package model

// Function names a function the Background Actions subsystem can call. Every value is declared
// here.
type Function string

const (
	PullNotifications          Function = "platform.pull_notifications"
	SyncRealTimeData           Function = "platform.sync_real_time_data"
	RegisterInvoices           Function = "platform.register_invoices"
	SyncExternalAddressIndexes Function = "platform.sync_external_address_indexes"
)
