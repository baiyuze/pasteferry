package rpc

import (
	"context"
	"fmt"
	"os"
	"path/filepath"
	"testing"
	"time"

	"google.golang.org/grpc"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/credentials/insecure"
	"google.golang.org/grpc/metadata"
	"google.golang.org/grpc/status"

	"github.com/baiyuze/pasteferry/client-core/internal/docpreview"
	"github.com/baiyuze/pasteferry/client-core/internal/store"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

func TestPreviewFileRPC(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	tmp := t.TempDir()
	db, err := store.Open(filepath.Join(tmp, "test.db"))
	if err != nil {
		t.Fatal(err)
	}
	defer db.Close()

	sample := filepath.Join(tmp, "note.txt")
	if err := os.WriteFile(sample, []byte("hello from transfer"), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := db.PutTransfer(store.Transfer{
		ID:        "tr-1",
		Direction: store.Incoming,
		DeviceID:  "peer-1",
		Status:    store.TransferDone,
		Paths:     []string{sample},
		CreatedAt: time.Now(),
		UpdatedAt: time.Now(),
	}); err != nil {
		t.Fatal(err)
	}

	s := NewServer(Deps{
		Store: db,
		PreviewClipFile: func(clipID, relPath string, offset int64, limit int) (*pb.PreviewFileResponse, error) {
			if clipID == "c-1" {
				return docpreview.PreviewResolved([]string{sample}, relPath, offset, limit)
			}
			return nil, store.ErrNotFound
		},
	}, NewHub(), "tok")

	port, server, err := s.Serve(ctx)
	if err != nil {
		t.Fatal(err)
	}
	defer server.Stop()

	conn, err := grpc.NewClient(fmt.Sprintf("127.0.0.1:%d", port), grpc.WithTransportCredentials(insecure.NewCredentials()))
	if err != nil {
		t.Fatal(err)
	}
	defer conn.Close()

	client := pb.NewDaemonServiceClient(conn)
	reqCtx, reqCancel := context.WithTimeout(ctx, 5*time.Second)
	defer reqCancel()
	auth := metadata.AppendToOutgoingContext(reqCtx, tokenHeader, "tok")

	// 1. clip_id 正常读取文本
	got, err := client.PreviewFile(auth, &pb.PreviewFileRequest{
		Owner:        &pb.PreviewFileRequest_ClipId{ClipId: "c-1"},
		RelativePath: "note.txt",
	})
	if err != nil || got.GetText() == nil || got.GetText().GetContent() != "hello from transfer" {
		t.Fatalf("clip PreviewFile failed: got=%+v err=%v", got, err)
	}

	// 2. transfer_id 正常列出顶层与读取文本
	trTop, err := client.PreviewFile(auth, &pb.PreviewFileRequest{
		Owner: &pb.PreviewFileRequest_TransferId{TransferId: "tr-1"},
	})
	if err != nil || trTop.GetDir() == nil || len(trTop.GetDir().GetEntries()) != 1 {
		t.Fatalf("transfer top PreviewFile failed: got=%+v err=%v", trTop, err)
	}

	// 3. 越权路径返回 PermissionDenied
	_, err = client.PreviewFile(auth, &pb.PreviewFileRequest{
		Owner:        &pb.PreviewFileRequest_TransferId{TransferId: "tr-1"},
		RelativePath: "../note.txt",
	})
	if status.Code(err) != codes.PermissionDenied {
		t.Fatalf("expected PermissionDenied, got %v", err)
	}
}
