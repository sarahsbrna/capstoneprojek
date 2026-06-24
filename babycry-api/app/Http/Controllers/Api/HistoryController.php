<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\History;
use Illuminate\Http\Request;

class HistoryController extends Controller
{
    public function index()
    {
        return response()->json(
            History::with('user')
                ->latest()
                ->get()
        );
    }

    public function userHistory($id)
    {
        return response()->json(
            History::where(
                'user_id',
                $id
            )
            ->latest()
            ->get()
        );
    }

    public function store(Request $request)
    {
        $request->validate([
            'user_id' => 'required',
            'baby_name' => 'required',
            'result' => 'required',
            'confidence' => 'required',
        ]);

        $history = History::create([
            'user_id' => $request->user_id,
            'baby_name' => $request->baby_name,
            'result' => $request->result,
            'confidence' => $request->confidence,
            'audio_file' => $request->audio_file,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Riwayat berhasil disimpan',
            'data' => $history
        ]);
    }

    public function destroy($id)
    {
        History::findOrFail($id)->delete();

        return response()->json([
            'success' => true,
            'message' => 'Riwayat berhasil dihapus'
        ]);
    }
}