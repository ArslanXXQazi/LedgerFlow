import 'package:flutter/material.dart';

IconData productIconFor(String name) {
  return switch (name) {
    'rice_bowl' => Icons.rice_bowl_outlined,
    'local_drink' => Icons.local_drink_outlined,
    'grain' => Icons.grain_rounded,
    'emoji_food_beverage' => Icons.emoji_food_beverage_outlined,
    'water_drop' => Icons.water_drop_outlined,
    'local_bar' => Icons.local_bar_outlined,
    'egg_alt' => Icons.egg_alt_outlined,
    'cookie' => Icons.cookie_outlined,
    'clean_hands' => Icons.clean_hands_outlined,
    'spa' => Icons.spa_outlined,
    'bakery_dining' => Icons.bakery_dining_outlined,
    'ramen_dining' => Icons.ramen_dining_outlined,
    _ => Icons.inventory_2_outlined,
  };
}
