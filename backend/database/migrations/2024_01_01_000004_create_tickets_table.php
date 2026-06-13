<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('tickets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('category_id')->constrained()->onDelete('cascade');
            $table->integer('number'); // Bilet raqami
            $table->string('title_uz');
            $table->string('title_ru');
            $table->boolean('is_active')->default(true);
            $table->integer('questions_count')->default(0);
            $table->timestamps();

            $table->unique(['category_id', 'number']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('tickets');
    }
};
