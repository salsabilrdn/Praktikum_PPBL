<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateBookRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'judul' => ['sometimes', 'required', 'string', 'max:200'],
            'penulis' => ['sometimes', 'required', 'string', 'max:255'],
            'penerbit' => ['sometimes', 'required', 'string', 'max:255'],
            'tahun_terbit' => ['sometimes', 'required', 'integer', 'between:1000,2100'],
            'stok' => ['sometimes', 'required', 'integer', 'min:0'],
            'cover' => ['nullable', 'file', 'mimes:jpg,jpeg,png', 'max:2048'],
        ];
    }

    public function messages(): array
    {
        return [
            'required' => ':attribute wajib diisi.',
            'integer' => ':attribute harus berupa bilangan bulat.',
            'cover.mimes' => 'Sampul harus berformat jpg, jpeg, atau png.',
            'cover.max' => 'Ukuran sampul maksimal 2 MB (2048 KB).',
            'cover.uploaded' => 'Sampul gagal diunggah. Periksa ukuran file.',
        ];
    }
}
