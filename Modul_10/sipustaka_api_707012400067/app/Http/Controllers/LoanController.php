<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreLoanRequest;
use App\Http\Requests\UpdateLoanRequest;
use App\Models\Loan;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class LoanController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        return response()->json($request->user()->loans()->with('book')->latest()->get());
    }

    public function store(StoreLoanRequest $request): JsonResponse
    {
        // Pemilik selalu berasal dari token, bukan user_id kiriman client.
        $loan = $request->user()->loans()->create($request->validated());

        return response()->json($loan->load('book'), 201);
    }

    public function show(Request $request, int|string $id): JsonResponse
    {
        return response()->json($this->findOwned($request, $id)->load('book'));
    }

    public function update(UpdateLoanRequest $request, int|string $id): JsonResponse
    {
        $loan = $this->findOwned($request, $id);
        $loan->update($request->validated());

        return response()->json($loan->load('book'));
    }

    public function destroy(Request $request, int|string $id): JsonResponse
    {
        $this->findOwned($request, $id)->delete();

        return response()->json(['message' => 'Peminjaman berhasil dihapus']);
    }

    private function findOwned(Request $request, int|string $id): Loan
    {
        $loan = Loan::findOrFail($id);
        abort_if($loan->user_id !== $request->user()->id, 403, 'Peminjaman ini bukan milik Anda');

        return $loan;
    }
}
