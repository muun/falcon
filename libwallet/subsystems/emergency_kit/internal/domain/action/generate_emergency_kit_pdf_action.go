package action

import (
	"context"
	"encoding/json"
	"os"
	"path/filepath"

	"github.com/go-errors/errors"

	libwallet "github.com/muun/libwallet/legacy"
	"github.com/muun/libwallet/subsystems/emergency_kit/internal/domain/model/go_render"
	ek_model "github.com/muun/libwallet/subsystems/emergency_kit/presentation/model"
)

type GenerateEmergencyKitPDFAction interface {
	Run(
		ctx context.Context,
		ekParams *libwallet.EKInput,
		outputPath string,
		language string,
	) (*ek_model.GeneratedEKPDF, error)
}

type generateEmergencyKitPDFAction struct{}

func NewGenerateEmergencyKitPDFAction() GenerateEmergencyKitPDFAction {
	return &generateEmergencyKitPDFAction{}
}

func (a *generateEmergencyKitPDFAction) Run(
	ctx context.Context,
	ekParams *libwallet.EKInput,
	outputPath string,
	language string,
) (*ek_model.GeneratedEKPDF, error) {
	outputPath = stripFilePrefix(outputPath)

	outputDir := filepath.Dir(outputPath)
	err := os.MkdirAll(outputDir, 0755)
	if err != nil {
		return nil, errors.Errorf("failed to create directory: %w", err)
	}

	ekInput := go_render.NewInput(
		ekParams.FirstEncryptedKey,
		ekParams.FirstFingerprint,
		ekParams.SecondEncryptedKey,
		ekParams.SecondFingerprint,
		libwallet.EkVersionCurrent,
	)

	metadata, err := libwallet.CreateEmergencyKitMetadata(ekParams)
	if err != nil {
		return nil, errors.Errorf("create metadata: %w", err)
	}

	metadataBytes, err := json.Marshal(&metadata)
	if err != nil {
		return nil, errors.Errorf("marshal metadata: %w", err)
	}

	result, err := go_render.Render(ctx, ekInput, metadataBytes, outputPath, language)
	if err != nil {
		return nil, err
	}

	if finalInfo, err := os.Stat(outputPath); err == nil {
		result.Profiling.KitSizeBytes = finalInfo.Size()
	}

	return &ek_model.GeneratedEKPDF{
		VerificationCode: result.VerificationCode,
		Version:          result.Version,
		Profiling:        result.Profiling,
	}, nil
}

func stripFilePrefix(path string) string {
	if len(path) > 7 && path[:7] == "file://" {
		return path[7:]
	}
	return path
}
