package webshare

import (
	"context"
	"os"
	"path/filepath"
	"testing"

	"github.com/baiyuze/pasteferry/client-core/internal/clipboard"
	"github.com/baiyuze/pasteferry/client-core/internal/store"
)

type previewStubEngine struct {
	paths map[string][]string
}

func (e previewStubEngine) SubmitLocal(context.Context, clipboard.Content, string, bool) (store.Clip, error) {
	return store.Clip{}, nil
}
func (e previewStubEngine) LocalPaths(id string) ([]string, error) { return e.paths[id], nil }
func (e previewStubEngine) ImagePreview(context.Context, string, int) (string, string, int, error) {
	return "", "", 0, nil
}
func (e previewStubEngine) SearchHistory(string, int, store.Filter) ([]store.Clip, error) {
	return nil, nil
}

func TestPreviewFileWebShare(t *testing.T) {
	tmp := t.TempDir()
	sample := filepath.Join(tmp, "hello.json")
	if err := os.WriteFile(sample, []byte(`{"ok":true}`), 0o644); err != nil {
		t.Fatal(err)
	}
	csvFile := filepath.Join(tmp, "data.csv")
	if err := os.WriteFile(csvFile, []byte("name,val\nalpha,1\nbeta,2\n"), 0o644); err != nil {
		t.Fatal(err)
	}

	s := &Server{
		opts: Options{
			Engine: previewStubEngine{paths: map[string][]string{
				"c1": {sample, csvFile},
			}},
		},
	}

	got, err := s.previewFile("c1", "hello.json", 0)
	if err != nil || got["kind"] != "text" {
		t.Fatalf("webshare text preview failed: got=%+v err=%v", got, err)
	}
	tbl, err := s.previewFile("c1", "data.csv", 0)
	if err != nil || tbl["kind"] != "table" {
		t.Fatalf("webshare csv table preview failed: got=%+v err=%v", tbl, err)
	}
	if _, err := s.previewFile("c1", "../hello.json", 0); err == nil {
		t.Fatal("expected traversal rejection")
	}
}
