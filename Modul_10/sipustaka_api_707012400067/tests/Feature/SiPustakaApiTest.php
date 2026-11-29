<?php

namespace Tests\Feature;

use App\Models\Book;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class SiPustakaApiTest extends TestCase
{
    use RefreshDatabase;

    private function bookData(): array
    {
        return ['judul' => 'Pemrograman Web', 'penulis' => 'Salsabila', 'penerbit' => 'Kampus', 'tahun_terbit' => 2026, 'stok' => 5];
    }

    public function test_register_login_and_logout_revoke_the_token(): void
    {
        $data = ['name' => 'Salsabila', 'email' => 'salsabila@example.test', 'password' => 'Praktikum123!', 'password_confirmation' => 'Praktikum123!'];
        $this->postJson('/api/auth/register', $data)->assertCreated()->assertJsonMissingPath('user.password');
        $this->postJson('/api/auth/login', ['email' => $data['email'], 'password' => 'salah'])->assertUnauthorized();
        $token = $this->postJson('/api/auth/login', $data)->assertOk()->json('access_token');
        $headers = ['Authorization' => 'Bearer '.$token];
        $this->getJson('/api/auth/me', $headers)->assertOk();
        $this->postJson('/api/auth/logout', [], $headers)->assertOk();
        // Menghapus instance user guard agar request berikutnya benar-benar autentikasi ulang.
        $this->app['auth']->forgetGuards();
        $this->getJson('/api/auth/me', $headers)->assertUnauthorized();
    }

    public function test_books_are_public_and_mutations_require_a_token(): void
    {
        $this->getJson('/api/books')->assertOk();
        $this->postJson('/api/books', $this->bookData())->assertUnauthorized();
        $book = Book::create($this->bookData());
        $this->patchJson('/api/books/'.$book->id, ['stok' => 2])->assertUnauthorized();
        $this->deleteJson('/api/books/'.$book->id)->assertUnauthorized();
        $this->getJson('/api/books/'.$book->id)->assertOk();
        $this->getJson('/api/books/'.$book->id.'/cover')->assertNotFound();
    }

    public function test_cover_upload_replace_and_delete_clean_private_storage(): void
    {
        Storage::fake('local');
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;
        $headers = ['Authorization' => 'Bearer '.$token];
        $response = $this->postJson('/api/books', [...$this->bookData(), 'cover' => UploadedFile::fake()->createWithContent('awal.jpg', file_get_contents(base_path('postman/fixtures/sampul-awal.jpg')))], $headers)->assertCreated();
        $id = $response->json('id');
        $response->assertJsonMissingPath('cover');
        $old = Book::findOrFail($id)->cover;
        Storage::disk('local')->assertExists($old);
        $this->get('/api/books/'.$id.'/cover')->assertOk()->assertHeader('Content-Type', 'image/jpeg');
        $this->post('/api/books/'.$id, ['_method' => 'PATCH', 'cover' => UploadedFile::fake()->createWithContent('baru.jpg', file_get_contents(base_path('postman/fixtures/sampul-baru.jpg')))], [...$headers, 'Accept' => 'application/json'])->assertOk();
        $new = Book::findOrFail($id)->cover;
        $this->assertNotSame($old, $new);
        Storage::disk('local')->assertMissing($old);
        Storage::disk('local')->assertExists($new);
        $this->deleteJson('/api/books/'.$id, [], $headers)->assertOk();
        Storage::disk('local')->assertMissing($new);
        $this->getJson('/api/books/'.$id.'/cover')->assertNotFound();
    }

    public function test_form_requests_reject_empty_invalid_and_oversized_input(): void
    {
        Storage::fake('local');
        $user = User::factory()->create();
        $headers = ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
        $this->postJson('/api/books', [], $headers)->assertUnprocessable()->assertJsonValidationErrors(['judul', 'penulis', 'penerbit', 'tahun_terbit', 'stok']);
        $this->postJson('/api/books', [...$this->bookData(), 'stok' => 'lima'], $headers)->assertUnprocessable()->assertJsonValidationErrors('stok');
        $this->postJson('/api/books', [...$this->bookData(), 'cover' => UploadedFile::fake()->createWithContent('besar.png', file_get_contents(base_path('postman/fixtures/terlalu-besar.png')))], $headers)->assertUnprocessable()->assertJsonValidationErrors('cover');
        $this->postJson('/api/books', [...$this->bookData(), 'cover' => UploadedFile::fake()->create('salah.txt', 10, 'text/plain')], $headers)->assertUnprocessable()->assertJsonValidationErrors('cover');
        $book = Book::create($this->bookData());
        $this->patchJson('/api/books/'.$book->id, ['cover' => UploadedFile::fake()->create('salah.txt', 10, 'text/plain')], $headers)->assertUnprocessable()->assertJsonValidationErrors('cover');
    }

    public function test_loan_crud_and_foreign_ownership_are_enforced(): void
    {
        $a = User::factory()->create();
        $b = User::factory()->create();
        $ha = ['Authorization' => 'Bearer '.$a->createToken('test')->plainTextToken];
        $hb = ['Authorization' => 'Bearer '.$b->createToken('test')->plainTextToken];
        $book = Book::create($this->bookData());
        $this->getJson('/api/loans')->assertUnauthorized();
        $this->postJson('/api/loans', ['book_id' => 99999, 'tanggal_pinjam' => '2026-11-28'], $ha)->assertUnprocessable();
        $id = $this->postJson('/api/loans', ['book_id' => $book->id, 'user_id' => $b->id, 'tanggal_pinjam' => '2026-11-28'], $ha)->assertCreated()->assertJsonPath('user_id', $a->id)->json('id');
        $this->getJson('/api/loans', $ha)->assertOk()->assertJsonCount(1);
        $this->app['auth']->forgetGuards();
        $this->getJson('/api/loans', $hb)->assertOk()->assertJsonCount(0);
        $this->app['auth']->forgetGuards();
        $this->getJson('/api/loans/'.$id, $ha)->assertOk();
        $this->app['auth']->forgetGuards();
        $this->patchJson('/api/loans/'.$id, ['status' => 'Dikembalikan'], $hb)->assertForbidden();
        $this->deleteJson('/api/loans/'.$id, [], $hb)->assertForbidden();
        $this->app['auth']->forgetGuards();
        $this->patchJson('/api/loans/'.$id, ['status' => 'Rusak'], $ha)->assertUnprocessable();
        $this->patchJson('/api/loans/'.$id, ['tanggal_kembali' => '2026-11-27'], $ha)->assertUnprocessable();
        $this->patchJson('/api/loans/'.$id, ['status' => 'Dikembalikan', 'tanggal_kembali' => '2026-11-29'], $ha)->assertOk()->assertJsonPath('status', 'Dikembalikan');
        $this->deleteJson('/api/loans/'.$id, [], $ha)->assertOk();
        $this->assertDatabaseMissing('loans', ['id' => $id]);
    }
}
