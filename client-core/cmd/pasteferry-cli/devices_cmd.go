package main

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"time"

	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

func findPairedDevice(ctx context.Context, c pb.DaemonServiceClient, query string) (*pb.Device, error) {
	devs, err := c.ListDevices(ctx, &pb.Empty{})
	if err != nil {
		return nil, err
	}
	for _, p := range devs.GetPeers() {
		if p.GetId() == query || strings.EqualFold(p.GetName(), query) {
			return p, nil
		}
	}
	return nil, fmt.Errorf("没有叫 %q 的已配对设备", query)
}

func unpairDevice(ctx context.Context, c pb.DaemonServiceClient, device string) error {
	if strings.TrimSpace(device) == "" {
		return errors.New("用法: pasteferry-cli unpair <设备名或 ID>")
	}
	ctx, cancel := context.WithTimeout(ctx, 10*time.Second)
	defer cancel()

	peer, err := findPairedDevice(ctx, c, device)
	if err != nil {
		return err
	}
	if _, err := c.Unpair(ctx, &pb.UnpairRequest{DeviceId: peer.GetId()}); err != nil {
		return err
	}
	fmt.Printf("✓ 已解除与 %s（%s）的配对\n", peer.GetName(), peer.GetId())
	return nil
}

func reconnectDevice(ctx context.Context, c pb.DaemonServiceClient, device string) error {
	if strings.TrimSpace(device) == "" {
		return errors.New("用法: pasteferry-cli reconnect <设备名或 ID>")
	}
	lookupCtx, lookupCancel := context.WithTimeout(ctx, 5*time.Second)
	peer, err := findPairedDevice(lookupCtx, c, device)
	lookupCancel()
	if err != nil {
		return err
	}

	fmt.Printf("正在尝试与 %s 重新建立直连…\n", peer.GetName())
	rcCtx, rcCancel := context.WithTimeout(ctx, 25*time.Second)
	defer rcCancel()
	resp, err := c.Reconnect(rcCtx, &pb.ReconnectRequest{DeviceId: peer.GetId()})
	if err != nil {
		return err
	}
	switch resp.GetKind() {
	case pb.ConnectionKind_CONNECTION_KIND_DIRECT:
		fmt.Printf("%s：直连\n", peer.GetName())
	case pb.ConnectionKind_CONNECTION_KIND_RELAY:
		fmt.Printf("%s：中转\n", peer.GetName())
	default:
		fmt.Printf("%s：离线或尚未连上\n", peer.GetName())
	}
	return nil
}
