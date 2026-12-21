package actions

import (
	"bytes"
	"context"
	"errors"
	"io"
	"time"
	"uuid"

	"go.laravel.com/db"
	"go.laravel.com/model"
	"go.laravel.com/storage"

	"app/models"
	"app/support/printfiles"
)

const (
	UploadLifetime = 15 * time.Minute
	ViewLifetime   = time.Hour
	MaxPhotoBytes  = 50 << 20
)

var (
	ErrUploaded   = errors.New("this photo is already uploaded")
	ErrNoUpload   = errors.New("no upload arrived for this photo")
	ErrNotAnImage = errors.New("the upload isn't a JPEG, HEIC or PNG image")
	ErrTooLarge   = printfiles.ErrTooLarge
)

var extensions = map[string]string{"image/jpeg": "jpg", "image/heic": "heic", "image/png": "png"}

// OwnPhoto loads one of user's photos by its route id; anyone else's is ErrNotFound.
func OwnPhoto(ctx context.Context, user models.User, id string) (models.Photo, error) {
	key, err := uuid.Parse(id)
	if err != nil {
		return models.Photo{}, ErrNotFound
	}
	photo, err := model.Query[models.Photo]().WhereEq("id", key).WhereEq("user_id", user.ID).First(ctx)
	if db.IsNotFound(err) {
		return photo, ErrNotFound
	}

	return photo, err
}

// UploadTarget signs a direct upload of photo's bytes to the default disk.
// Asking again (after a failure or expiry) signs a new one.
func UploadTarget(ctx context.Context, photo *models.Photo, contentType string, size int64) (storage.SignedRequest, error) {
	if photo.Status == models.PhotoUploaded {
		return storage.SignedRequest{}, ErrUploaded
	}
	path := "photos/" + photo.UserID.String() + "/" + photo.ID.String() + "." + extensions[contentType]
	if err := model.Update(ctx, photo, db.Values{"path": path, "content_type": contentType, "bytes": size}); err != nil {
		return storage.SignedRequest{}, err
	}

	return storage.TemporaryUploadURLWithType(ctx, path, UploadLifetime, contentType)
}

// ConfirmUpload marks photo uploaded once its file is on the disk, has the
// declared size and starts like the declared image type. A bad file is
// deleted so the app can upload again. Confirming twice is harmless.
func ConfirmUpload(ctx context.Context, photo *models.Photo) error {
	if photo.Status == models.PhotoUploaded {
		return nil
	}
	if photo.Path == nil || photo.Bytes == nil || photo.ContentType == nil {
		return ErrNoUpload
	}
	meta, err := storage.Stat(ctx, *photo.Path)
	if err != nil {
		if exists, _ := storage.Exists(ctx, *photo.Path); !exists {
			return ErrNoUpload
		}
		return err
	}
	if meta.Size != *photo.Bytes || !looksLike(ctx, *photo.Path, *photo.ContentType) {
		_ = storage.Delete(ctx, *photo.Path)
		return ErrNotAnImage
	}
	if err := fits(ctx, *photo.Path, *photo.ContentType); err != nil {
		_ = storage.Delete(ctx, *photo.Path)
		return err
	}

	return model.Update(ctx, photo, db.Values{"status": models.PhotoUploaded})
}

// looksLike checks the file's first bytes, since a signed URL only fixes the
// Content-Type header a client sends, not what it sends (filesystem.md).
func looksLike(ctx context.Context, path, contentType string) bool {
	f, err := storage.ReadStream(ctx, path)
	if err != nil {
		return false
	}
	defer f.Close()
	head := make([]byte, 12)
	if _, err := io.ReadFull(f, head); err != nil {
		return false
	}
	switch contentType {
	case "image/jpeg":
		return bytes.HasPrefix(head, []byte{0xFF, 0xD8, 0xFF})
	case "image/png":
		return bytes.HasPrefix(head, []byte("\x89PNG\r\n\x1a\n"))
	case "image/heic":
		brand := string(head[8:12])
		return string(head[4:8]) == "ftyp" && (brand == "heic" || brand == "heix" || brand == "mif1" || brand == "msf1")
	}

	return false
}

// fits refuses a photo too large to decode (an image bomb) before it can
// reach a print file.
func fits(ctx context.Context, path, contentType string) error {
	if !printfiles.Decodable(contentType) {
		return nil
	}
	f, err := storage.ReadStream(ctx, path)
	if err != nil {
		return err
	}
	defer f.Close()

	return printfiles.CheckSize(f)
}

// DeleteFiles removes stored photo files, best effort: a leftover file is
// only wasted space.
func DeleteFiles(ctx context.Context, paths []string) {
	for _, p := range paths {
		_ = storage.Delete(ctx, p)
	}
}
