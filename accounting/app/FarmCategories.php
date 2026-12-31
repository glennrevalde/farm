<?php
declare(strict_types=1);

/**
 * The farm's item categories in the books, and the items the farm's own postings use.
 *
 * Feeding, medication, vaccination and vitamins pick their items from the inventory items of one category
 * each (USES); the other categories are the farm's former purchase categories, for everything else the farm buys.
 */
final class FarmCategories
{
    public const FEEDS     = 'Feeds & Feeding Supplies';
    public const MEDICINES = 'Medicines';
    public const VACCINES  = 'Vaccines';
    public const VITAMINS  = 'Vitamins & Supplements';
    public const LIVESTOCK = 'Livestock';

    /** Every category, in the order the Category List shows them on a new farm */
    public const NAMES = [
        self::FEEDS, self::MEDICINES, self::VACCINES, self::VITAMINS,
        'Breeding & Reproduction', 'Sanitation & Waste Management', 'Housing & Facilities', 'Farm Equipment & Tools',
        'Maintenance & Parts', 'Utilities & Consumables', 'Administration & Records', 'Others', self::LIVESTOCK,
    ];

    /** farm use => category name */
    public const USES = [
        'feed'        => self::FEEDS,
        'medication'  => self::MEDICINES,
        'vaccination' => self::VACCINES,
        'vitamins'    => self::VITAMINS,
    ];

    /** inventory asset account (chart of accounts code) of the items of a category; others use 1200 */
    public const ASSET_ACCOUNTS = [
        self::FEEDS => '1201', self::MEDICINES => '1202', self::VACCINES => '1203', self::VITAMINS => '1204',
    ];

    /** Non-stock items the farm postings sell through (one line per animal) */
    public const ITEM_LIVESTOCK_SALE = 'FARM-LIVESTOCK';
    public const ITEM_CARCASS_SALE   = 'FARM-CARCASS';

    /** The category id of a farm use (feed / medication / vaccination / vitamins), or null */
    public static function idFor(string $use): ?int
    {
        $name = self::USES[$use] ?? null;
        if ($name === null) {
            return null;
        }
        $id = DB::value('SELECT id FROM item_categories WHERE name = :n', ['n' => $name]);
        return $id ? (int)$id : null;
    }
}
