package presentation

import (
	"context"

	libwallet "github.com/muun/libwallet/legacy"
	ek_model "github.com/muun/libwallet/subsystems/emergency_kit/presentation/model"
)

type EmergencyKit interface {
	GenerateEmergencyKitPDF(
		ctx context.Context,
		ekParams *libwallet.EKInput,
		outputPath string,
		language string,
	) (*ek_model.GeneratedEKPDF, error)
}
