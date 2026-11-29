<?php

namespace App\Http\Controllers;

use App\Models\Post;
use App\Http\Requests\StorePostRequest;
use App\Http\Requests\UpdatePostRequest;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class PostController extends Controller
{
    // GET /api/posts - semua artikel
    public function index(): JsonResponse
    {
        return response()->json(Post::latest()->get());
    }

    // POST /api/posts - tambah artikel dengan file
    public function store(StorePostRequest $request): JsonResponse
    {
        $data = $request->safe()->only(['title', 'content']);

        // Simpan file jika ada lampiran
        if ($request->hasFile('file')) {
            $data = [
                ...$data,
                ...$this->storeFile($request->file('file'))
            ];
        }

        $post = $request->user()->posts()->create($data);

        return response()->json($post, 201);
    }

    // GET /api/posts/{id} - melihat satu artikel
    public function show(int|string $id): JsonResponse
    {
        return response()->json($this->findPost($id));
    }

    // PATCH /api/posts/{id} - mengubah artikel
    public function update(
        UpdatePostRequest $request,
        int|string $id
    ): JsonResponse {
        $post = $this->findOwnedPost($request, $id);

        $data = $request->safe()->only(['title', 'content']);

        if ($request->hasFile('file')) {

            // Mengganti lampiran lama
            $this->deleteFile($post);

            $data = [
                ...$data,
                ...$this->storeFile($request->file('file'))
            ];

        } elseif ($request->boolean('remove_file')) {

            // Menghapus lampiran tanpa mengganti
            $this->deleteFile($post);

            $data = [
                ...$data,
                'file_path' => null,
                'file_name' => null
            ];
        }

        $post->update($data);

        return response()->json($post);
    }

    // DELETE /api/posts/{id} - menghapus artikel dan file
    public function destroy(
        Request $request,
        int|string $id
    ): JsonResponse {
        $post = $this->findOwnedPost($request, $id);

        $this->deleteFile($post);
        $post->delete();

        return response()->json([
            'message' => 'Post berhasil dihapus'
        ]);
    }

    // GET /api/posts/{id}/file - membuka lampiran
    public function file(int|string $id): StreamedResponse
    {
        $post = $this->findPost($id);

        /** @var \Illuminate\Filesystem\FilesystemAdapter $disk */
        $disk = Storage::disk('local');

        if (
            ! $post->file_path ||
            ! $disk->exists($post->file_path)
        ) {
            abort(404, 'File tidak ditemukan');
        }

        // Membuka gambar atau PDF langsung di browser
        return $disk->response(
            $post->file_path,
            $post->file_name,
            [],
            'inline'
        );
    }

    // Menyimpan file ke storage/app/private/posts
    private function storeFile(UploadedFile $file): array
    {
        return [
            'file_path' => $file->store('posts', 'local'),
            'file_name' => $file->getClientOriginalName(),
        ];
    }

    // Menghapus file lampiran lama
    private function deleteFile(Post $post): void
    {
        if ($post->file_path) {
            Storage::disk('local')->delete($post->file_path);
        }
    }

    // Memeriksa kepemilikan artikel
    private function findOwnedPost(
        Request $request,
        int|string $id
    ): Post {
        $post = $this->findPost($id);

        if ($post->user_id != $request->user()->id) {
            abort(
                403,
                'Anda tidak memiliki izin untuk mengubah post ini'
            );
        }

        return $post;
    }

    // Mencari artikel berdasarkan ID
    private function findPost(int|string $id): Post
    {
        $post = Post::find($id);

        if (! $post) {
            abort(404, 'Post tidak ditemukan');
        }

        return $post;
    }
}
