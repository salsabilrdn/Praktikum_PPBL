<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreBookRequest;
use App\Http\Requests\UpdateBookRequest;
use App\Models\Book;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class BookController extends Controller
{
    // GET /api/books - menampilkan semua buku
    public function index(): JsonResponse
    {
        return response()->json(Book::latest()->get());
    }

    // GET /api/books/{id} - menampilkan detail buku
    public function show(int|string $id): JsonResponse
    {
        return response()->json(Book::findOrFail($id));
    }

    // POST /api/books - menambahkan buku
    public function store(StoreBookRequest $request): JsonResponse
    {
        $data = $request->safe()->only([
            'judul',
            'penulis',
            'penerbit',
            'tahun_terbit',
            'stok'
        ]);

        // Menyimpan sampul jika ada file
        if ($request->hasFile('cover')) {
            $data['cover'] = $request->file('cover')->store(
                'books',
                'local'
            );

            $data['cover_name'] = $request->file('cover')
                ->getClientOriginalName();
        }

        return response()->json(Book::create($data), 201);
    }

    // PATCH /api/books/{id} - memperbarui buku
    // Untuk upload file gunakan POST + _method=PATCH
    public function update(
        UpdateBookRequest $request,
        int|string $id
    ): JsonResponse {
        $book = Book::findOrFail($id);

        $data = $request->safe()->only([
            'judul',
            'penulis',
            'penerbit',
            'tahun_terbit',
            'stok'
        ]);

        $oldCover = $book->cover;

        // Mengganti sampul buku
        if ($request->hasFile('cover')) {
            $data['cover'] = $request->file('cover')->store(
                'books',
                'local'
            );

            $data['cover_name'] = $request->file('cover')
                ->getClientOriginalName();
        }

        $book->update($data);

        // Menghapus sampul lama jika ada penggantian
        if (isset($data['cover']) && $oldCover) {
            Storage::disk('local')->delete($oldCover);
        }

        return response()->json($book);
    }

    // DELETE /api/books/{id} - menghapus buku
    public function destroy(int|string $id): JsonResponse
    {
        $book = Book::findOrFail($id);

        $cover = $book->cover;

        $book->delete();

        // Menghapus file sampul dari penyimpanan
        if ($cover) {
            Storage::disk('local')->delete($cover);
        }

        return response()->json([
            'message' => 'Buku berhasil dihapus'
        ]);
    }

    // GET /api/books/{id}/cover - membuka sampul buku
    public function cover(int|string $id): StreamedResponse
    {
        $book = Book::findOrFail($id);

        // Memberikan informasi tipe objek kepada VS Code
        /** @var \Illuminate\Filesystem\FilesystemAdapter $disk */
        $disk = Storage::disk('local');

        // Memastikan sampul tersedia
        abort_unless(
            $book->cover && $disk->exists($book->cover),
            404,
            'Sampul tidak ditemukan'
        );

        // Menampilkan gambar sampul di browser
        return $disk->response(
            $book->cover,
            $book->cover_name,
            [],
            'inline'
        );
    }
}
