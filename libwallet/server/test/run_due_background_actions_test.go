package test

import (
	"context"
	"testing"

	"github.com/go-errors/errors"
	"github.com/stretchr/testify/require"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	"github.com/muun/libwallet/platform/secret"
	"github.com/muun/libwallet/server"
	"github.com/muun/libwallet/server/api"
	ba_model "github.com/muun/libwallet/subsystems/background_actions/presentation/model"
)

const recoveryCode = "LA2Y-MXQ4-5RBN-EZ7K-8VUD-PCH3-STW9-JF4A"

func TestRunDueBackgroundActionsScrubsTheCancellationError(t *testing.T) {
	ctx, cancel := context.WithCancel(t.Context())
	runner := cancelingRunner{
		cancel: cancel,
		err:    errors.New("failed with " + recoveryCode),
	}
	walletServer := server.NewWalletServer(
		nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, runner, nil, nil,
	)

	request := api.RunDueBackgroundActionsRequest_builder{
		ExecutionContext: api.ExecutionContext_ANDROID_FOREGROUND,
	}.Build()
	_, err := walletServer.RunDueBackgroundActions(ctx, request)

	grpcStatus := status.Convert(err)
	require.Equal(t, codes.Canceled, grpcStatus.Code())
	require.Equal(t, "failed with "+secret.ScrubbedPlaceholder, grpcStatus.Message())
}

// cancelingRunner cancels the call and then fails with err.
type cancelingRunner struct {
	cancel context.CancelFunc
	err    error
}

func (r cancelingRunner) RunDue(context.Context, ba_model.ExecutionContext) error {
	r.cancel()
	return r.err
}

func (r cancelingRunner) Reset(context.Context) error {
	return nil
}
