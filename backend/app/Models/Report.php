<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Report extends Model
{
    // Case status values (same words used by the mobile map)
    public const STATUSES = [
        'New',
        'Rescue in Progress',
        'Rescued',
    ];

    // Options shown on the mobile report form
    public const ANIMAL_TYPES = [
        'Dog',
        'Cat',
        'Bird',
        'Wildlife',
        'Other',
    ];

    public const CATEGORIES = [
        'Injured',
        'Abandoned',
        'Trapped',
        'Lost Pet',
        'Suspected Cruelty',
    ];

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

    // CSS class for the status label (pink = New, yellow = Rescue in Progress, mint = Rescued)
    public function getStatusClassAttribute(): string
    {
        return match ($this->status) {
            'Rescue in Progress' => 'status-progress',
            'Rescued' => 'status-rescued',
            default => 'status-new',
        };
    }

    // The user who submitted the report
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
