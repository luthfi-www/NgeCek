<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Notifikasi;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotifikasiController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $items = Notifikasi::where('user_id', $request->user()->id)
            ->orderByDesc('id')
            ->get()
            ->map(fn (Notifikasi $n) => [
                'id' => $n->id,
                'user_id' => $n->user_id,
                'judul' => $n->judul,
                'pesan' => $n->pesan,
                'dibaca' => $n->dibaca,
                'created_at' => $n->created_at?->toIso8601String(),
            ]);

        return response()->json(['data' => $items]);
    }

    public function markAsRead(Request $request, int $id): JsonResponse
    {
        $notifikasi = Notifikasi::find($id);

        if (! $notifikasi || $notifikasi->user_id !== $request->user()->id) {
            return response()->json(['message' => 'Notifikasi tidak ditemukan.'], 404);
        }

        $notifikasi->update(['dibaca' => true]);

        return response()->json([
            'message' => 'Notifikasi ditandai sudah dibaca.',
        ]);
    }

    public function markAllAsRead(Request $request): JsonResponse
    {
        Notifikasi::where('user_id', $request->user()->id)
            ->where('dibaca', false)
            ->update(['dibaca' => true]);

        return response()->json([
            'message' => 'Semua notifikasi ditandai sudah dibaca.',
        ]);
    }
}
