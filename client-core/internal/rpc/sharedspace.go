package rpc

import (
	"context"
	"errors"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	"github.com/baiyuze/pasteferry/client-core/internal/sharedspace"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

// SharedSpace 是共享空间在 rpc 层的接口，实现在 internal/sharedspace。
type SharedSpace interface {
	Status() *pb.SharedSpaceStatus
	ValidateDir(path string) *pb.ValidateSharedSpaceDirResponse
	UpdateConfig(req *pb.UpdateSharedSpaceConfigRequest) (*pb.SharedSpaceStatus, error)
	ListEntries(parentDir, query string) (*pb.ListSharedSpaceEntriesResponse, error)
	ImportPaths(sources []string, targetDir, conflictPolicy string) (*pb.ImportToSharedSpaceResponse, error)
	CreateFolder(parentDir, name string) error
	DeleteEntry(relPath string) error
	TriggerSync() *pb.SharedSpaceStatus
	ForceDownload(relPath string, allowRelay bool) error
	ListTrash() (*pb.ListSharedSpaceTrashResponse, error)
	RestoreTrash(id string) error
	DeleteTrash(id string) error
	EmptyTrash() error
	ListEvents(limit int) (*pb.ListSharedSpaceEventsResponse, error)
	ResolveConflict(id, action string) error
	ConfirmCircuitBreaker(confirmDelete bool) *pb.SharedSpaceStatus
	PreviewFile(relPath string, offset int64, limit int) (*pb.PreviewFileResponse, error)
	DiagSnapshot() string
}

func EventSharedSpaceChanged(st *pb.SharedSpaceStatus) *pb.Event {
	return &pb.Event{Payload: &pb.Event_SharedSpaceChanged{SharedSpaceChanged: st}}
}

func (s *Server) sharedSpace() (SharedSpace, error) {
	if s.deps.SharedSpace == nil {
		return nil, status.Error(codes.Unimplemented, "当前版本不支持共享空间")
	}
	return s.deps.SharedSpace, nil
}

func sharedSpaceErr(err error) error {
	if err == nil {
		return nil
	}
	switch {
	case errors.Is(err, sharedspace.ErrInvalidPath):
		return status.Error(codes.InvalidArgument, err.Error())
	case errors.Is(err, sharedspace.ErrForbiddenPath):
		return status.Error(codes.PermissionDenied, err.Error())
	case errors.Is(err, sharedspace.ErrNotFound):
		return status.Error(codes.NotFound, err.Error())
	case errors.Is(err, sharedspace.ErrRootUnavailable):
		return status.Error(codes.FailedPrecondition, err.Error())
	default:
		return status.Error(codes.Internal, err.Error())
	}
}

func (s *Server) GetSharedSpaceStatus(context.Context, *pb.Empty) (*pb.SharedSpaceStatus, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	return ss.Status(), nil
}

func (s *Server) ValidateSharedSpaceDir(_ context.Context, req *pb.ValidateSharedSpaceDirRequest) (*pb.ValidateSharedSpaceDirResponse, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	return ss.ValidateDir(req.GetPath()), nil
}

func (s *Server) UpdateSharedSpaceConfig(_ context.Context, req *pb.UpdateSharedSpaceConfigRequest) (*pb.SharedSpaceStatus, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	st, err := ss.UpdateConfig(req)
	if err != nil {
		return nil, status.Error(codes.FailedPrecondition, err.Error())
	}
	return st, nil
}

func (s *Server) ListSharedSpaceEntries(_ context.Context, req *pb.ListSharedSpaceEntriesRequest) (*pb.ListSharedSpaceEntriesResponse, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	resp, err := ss.ListEntries(req.GetParentDir(), req.GetQuery())
	if err != nil {
		return nil, sharedSpaceErr(err)
	}
	return resp, nil
}

func (s *Server) ImportToSharedSpace(_ context.Context, req *pb.ImportToSharedSpaceRequest) (*pb.ImportToSharedSpaceResponse, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	resp, err := ss.ImportPaths(req.GetSourcePaths(), req.GetTargetDir(), req.GetConflictPolicy())
	if err != nil {
		return nil, sharedSpaceErr(err)
	}
	return resp, nil
}

func (s *Server) CreateSharedSpaceFolder(_ context.Context, req *pb.CreateSharedSpaceFolderRequest) (*pb.Empty, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	if err := ss.CreateFolder(req.GetParentDir(), req.GetName()); err != nil {
		return nil, sharedSpaceErr(err)
	}
	return &pb.Empty{}, nil
}

func (s *Server) DeleteSharedSpaceEntry(_ context.Context, req *pb.DeleteSharedSpaceEntryRequest) (*pb.Empty, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	if err := ss.DeleteEntry(req.GetRelPath()); err != nil {
		return nil, sharedSpaceErr(err)
	}
	return &pb.Empty{}, nil
}

func (s *Server) TriggerSharedSpaceSync(context.Context, *pb.Empty) (*pb.SharedSpaceStatus, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	return ss.TriggerSync(), nil
}

func (s *Server) ForceDownloadSharedSpaceEntry(_ context.Context, req *pb.ForceDownloadSharedSpaceEntryRequest) (*pb.Empty, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	if err := ss.ForceDownload(req.GetRelPath(), req.GetAllowRelay()); err != nil {
		return nil, sharedSpaceErr(err)
	}
	return &pb.Empty{}, nil
}

func (s *Server) ListSharedSpaceTrash(context.Context, *pb.Empty) (*pb.ListSharedSpaceTrashResponse, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	resp, err := ss.ListTrash()
	if err != nil {
		return nil, sharedSpaceErr(err)
	}
	return resp, nil
}

func (s *Server) RestoreSharedSpaceTrash(_ context.Context, req *pb.SharedSpaceTrashRef) (*pb.Empty, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	if err := ss.RestoreTrash(req.GetId()); err != nil {
		return nil, sharedSpaceErr(err)
	}
	return &pb.Empty{}, nil
}

func (s *Server) DeleteSharedSpaceTrash(_ context.Context, req *pb.SharedSpaceTrashRef) (*pb.Empty, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	if err := ss.DeleteTrash(req.GetId()); err != nil {
		return nil, sharedSpaceErr(err)
	}
	return &pb.Empty{}, nil
}

func (s *Server) EmptySharedSpaceTrash(context.Context, *pb.Empty) (*pb.Empty, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	if err := ss.EmptyTrash(); err != nil {
		return nil, sharedSpaceErr(err)
	}
	return &pb.Empty{}, nil
}

func (s *Server) ListSharedSpaceEvents(_ context.Context, req *pb.ListSharedSpaceEventsRequest) (*pb.ListSharedSpaceEventsResponse, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	resp, err := ss.ListEvents(int(req.GetLimit()))
	if err != nil {
		return nil, sharedSpaceErr(err)
	}
	return resp, nil
}

func (s *Server) ResolveSharedSpaceConflict(_ context.Context, req *pb.ResolveSharedSpaceConflictRequest) (*pb.Empty, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	if err := ss.ResolveConflict(req.GetId(), req.GetAction()); err != nil {
		return nil, sharedSpaceErr(err)
	}
	return &pb.Empty{}, nil
}

func (s *Server) ConfirmSharedSpaceCircuitBreaker(_ context.Context, req *pb.ConfirmSharedSpaceCircuitBreakerRequest) (*pb.SharedSpaceStatus, error) {
	ss, err := s.sharedSpace()
	if err != nil {
		return nil, err
	}
	return ss.ConfirmCircuitBreaker(req.GetConfirmDelete()), nil
}
