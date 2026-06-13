@extends('admin.layouts.app')
@section('title', isset($question) ? 'Savolni tahrirlash' : 'Savol qo\'shish')
@section('page-title', isset($question) ? 'Savolni tahrirlash' : 'Yangi savol')

@section('topbar-actions')
<a href="{{ route('admin.questions.index') }}" class="btn btn-outline-secondary btn-sm">
    <i class="bi bi-arrow-left me-1"></i>Orqaga
</a>
@endsection

@section('content')
<form method="POST" action="{{ isset($question) ? route('admin.questions.update', $question) : route('admin.questions.store') }}" enctype="multipart/form-data">
    @csrf
    @if(isset($question)) @method('PUT') @endif

    <div class="row g-3">
        <div class="col-md-8">
            <!-- Savol matni -->
            <div class="form-card mb-3">
                <h6 class="fw-600 mb-3" style="color:#1A2332;"><i class="bi bi-question-circle me-2 text-primary"></i>Savol matni</h6>
                <div class="mb-3">
                    <label class="form-label">O'zbekcha savol <span class="text-danger">*</span></label>
                    <textarea name="question_uz" class="form-control @error('question_uz') is-invalid @enderror" rows="3" required>{{ old('question_uz', $question->question_uz ?? '') }}</textarea>
                    @error('question_uz')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="mb-3">
                    <label class="form-label">Ruscha savol <span class="text-danger">*</span></label>
                    <textarea name="question_ru" class="form-control @error('question_ru') is-invalid @enderror" rows="3" required>{{ old('question_ru', $question->question_ru ?? '') }}</textarea>
                    @error('question_ru')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div>
                    <label class="form-label">Savol rasmi</label>
                    <input type="file" name="image" class="form-control" accept="image/*">
                    @if(isset($question) && $question->image)
                        <div class="mt-2">
                            <img src="{{ asset('storage/'.$question->image) }}" height="80" style="border-radius:8px; border:1px solid #E0E7EF;">
                        </div>
                    @endif
                </div>
            </div>

            <!-- Variantlar -->
            <div class="form-card mb-3">
                <h6 class="fw-600 mb-3" style="color:#1A2332;"><i class="bi bi-list-check me-2 text-primary"></i>Javob variantlari</h6>
                @php
                    $options = old('options', isset($question) ? $question->options : [
                        ['text_uz' => '', 'text_ru' => ''],
                        ['text_uz' => '', 'text_ru' => ''],
                        ['text_uz' => '', 'text_ru' => ''],
                        ['text_uz' => '', 'text_ru' => ''],
                    ]);
                    $correctOption = old('correct_option', $question->correct_option ?? 0);
                @endphp

                @foreach($options as $idx => $opt)
                <div class="p-3 mb-2 border rounded" style="border-color: {{ $idx == $correctOption ? '#4CAF50 !important' : '#E0E7EF' }}; background: {{ $idx == $correctOption ? '#F1F8E9' : '#FAFBFC' }};">
                    <div class="d-flex align-items-center gap-2 mb-2">
                        <input type="radio" name="correct_option" value="{{ $idx }}" class="form-check-input mt-0" id="opt_{{ $idx }}"
                            @if($idx == $correctOption) checked @endif
                            style="width:18px; height:18px;">
                        <label for="opt_{{ $idx }}" class="fw-600" style="font-size:13px; color: {{ $idx == $correctOption ? '#2E7D32' : '#546E7A' }};">
                            {{ chr(65 + $idx) }} varianti @if($idx == $correctOption)(To'g'ri javob)@endif
                        </label>
                    </div>
                    <div class="row g-2">
                        <div class="col-md-6">
                            <input type="text" name="options[{{ $idx }}][text_uz]" class="form-control form-control-sm"
                                placeholder="O'zbekcha variant"
                                value="{{ old("options.{$idx}.text_uz", $opt['text_uz'] ?? '') }}" required>
                        </div>
                        <div class="col-md-6">
                            <input type="text" name="options[{{ $idx }}][text_ru]" class="form-control form-control-sm"
                                placeholder="Ruscha variant"
                                value="{{ old("options.{$idx}.text_ru", $opt['text_ru'] ?? '') }}" required>
                        </div>
                    </div>
                </div>
                @endforeach
            </div>

            <!-- Tushuntirish -->
            <div class="form-card">
                <h6 class="fw-600 mb-3" style="color:#1A2332;"><i class="bi bi-info-circle me-2 text-primary"></i>Tushuntirish</h6>
                <div class="mb-3">
                    <label class="form-label">O'zbekcha tushuntirish</label>
                    <textarea name="explanation_uz" class="form-control" rows="2">{{ old('explanation_uz', $question->explanation_uz ?? '') }}</textarea>
                </div>
                <div>
                    <label class="form-label">Ruscha tushuntirish</label>
                    <textarea name="explanation_ru" class="form-control" rows="2">{{ old('explanation_ru', $question->explanation_ru ?? '') }}</textarea>
                </div>
            </div>
        </div>

        <div class="col-md-4">
            <!-- Meta -->
            <div class="form-card mb-3">
                <h6 class="fw-600 mb-3" style="color:#1A2332;">Parametrlar</h6>
                <div class="mb-3">
                    <label class="form-label">Bilet</label>
                    <select name="ticket_id" class="form-select">
                        <option value="">Bilet tanlang</option>
                        @foreach($tickets as $ticket)
                            <option value="{{ $ticket->id }}" @selected(old('ticket_id', $question->ticket_id ?? '') == $ticket->id)>
                                Bilet #{{ $ticket->number }}
                            </option>
                        @endforeach
                    </select>
                </div>
                <div class="mb-3">
                    <label class="form-label">Kategoriya</label>
                    <select name="category_id" class="form-select">
                        <option value="">Kategoriya tanlang</option>
                        @foreach($categories as $cat)
                            <option value="{{ $cat->id }}" @selected(old('category_id', $question->category_id ?? '') == $cat->id)>
                                {{ $cat->code }} - {{ $cat->name_uz }}
                            </option>
                        @endforeach
                    </select>
                </div>
                <div class="mb-3">
                    <label class="form-label">Qiyinlik darajasi</label>
                    <select name="difficulty" class="form-select" required>
                        <option value="easy" @selected(old('difficulty', $question->difficulty ?? 'medium') == 'easy')>Oson</option>
                        <option value="medium" @selected(old('difficulty', $question->difficulty ?? 'medium') == 'medium')>O'rta</option>
                        <option value="hard" @selected(old('difficulty', $question->difficulty ?? 'medium') == 'hard')>Qiyin</option>
                    </select>
                </div>
                <div class="mb-3">
                    <label class="form-label">Mavzu</label>
                    <input type="text" name="topic" class="form-control" placeholder="signs, rules, priority..." value="{{ old('topic', $question->topic ?? '') }}">
                </div>
                <div class="mb-3">
                    <label class="form-label">Tartib raqami</label>
                    <input type="number" name="order" class="form-control" value="{{ old('order', $question->order ?? 0) }}">
                </div>
                <div class="form-check form-switch">
                    <input class="form-check-input" type="checkbox" name="is_active" id="is_active" value="1"
                        @if(old('is_active', $question->is_active ?? true)) checked @endif>
                    <label class="form-check-label" for="is_active">Faol</label>
                </div>
            </div>

            <button type="submit" class="btn btn-primary w-100">
                <i class="bi bi-check-lg me-2"></i>{{ isset($question) ? 'Yangilash' : 'Saqlash' }}
            </button>
        </div>
    </div>
</form>
@endsection
