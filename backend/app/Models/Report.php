<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Report extends Model
{
    protected $fillable = [
        'user_id',
        'animal_type',
        'category',
        'description',
        'photo_path',
        'latitude',
        'longitude',
        'user_agent',
        'reported_at',
        'status',
    ];

    protected $casts = [
        'reported_at' => 'datetime',
        'latitude' => 'decimal:7',
        'longitude' => 'decimal:7',
    ];
}
