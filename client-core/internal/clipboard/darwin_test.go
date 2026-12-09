//go:build darwin

package clipboard

import "testing"

func TestIsRemoteClipboard(t *testing.T) {
	if !isRemoteClipboard([]string{"public.file-url", "com.apple.is-remote-clipboard"}) {
		t.Fatal("expected com.apple.is-remote-clipboard to be detected as remote")
	}
	if isRemoteClipboard([]string{"public.file-url", "public.utf8-plain-text"}) {
		t.Fatal("local pasteboard types falsely marked as remote")
	}
	if isRemoteClipboard(nil) {
		t.Fatal("nil types falsely marked as remote")
	}
}
