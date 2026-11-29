<?php

namespace App\Http\Requests;

use App\Models\Loan;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Validator;

class UpdateLoanRequest extends FormRequest
{
    public function authorize(): bool
    {
        $loan = Loan::findOrFail($this->route('id'));

        return $loan->user_id === $this->user()->id;
    }

    public function rules(): array
    {
        return [
            'book_id' => ['sometimes', 'required', 'integer', 'exists:books,id'],
            'tanggal_pinjam' => ['sometimes', 'required', 'date'],
            'tanggal_kembali' => ['sometimes', 'nullable', 'date'],
            'status' => ['sometimes', 'required', 'in:Dipinjam,Dikembalikan'],
        ];
    }

    public function messages(): array
    {
        return ['required' => ':attribute wajib diisi.', 'book_id.exists' => 'Buku tidak ditemukan.',
            'status.in' => 'Status harus Dipinjam atau Dikembalikan.'];
    }

    public function after(): array
    {
        return [function (Validator $validator): void {
            if ($validator->errors()->isNotEmpty()) {
                return;
            }
            $loan = Loan::find($this->route('id'));
            $start = $this->input('tanggal_pinjam', $loan?->tanggal_pinjam?->format('Y-m-d'));
            $end = $this->input('tanggal_kembali', $loan?->tanggal_kembali?->format('Y-m-d'));
            if ($start && $end && strtotime($end) < strtotime($start)) {
                $validator->errors()->add('tanggal_kembali', 'Tanggal kembali tidak boleh sebelum tanggal pinjam.');
            }
        }];
    }
}
