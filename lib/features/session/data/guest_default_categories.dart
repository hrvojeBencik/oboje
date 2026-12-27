import '../../../core/db/converters.dart' show CategoryKind;

/// The categories every new space starts with, exactly as
/// `seed_default_categories` creates them on the server
/// (`supabase/migrations/20261129000400_solo_spaces.sql`).
const List<({String name, String icon, String color, CategoryKind kind})>
guestDefaultCategories = [
  (
    name: 'Groceries',
    icon: 'cart',
    color: '#4A6B5D',
    kind: CategoryKind.expense,
  ),
  (name: 'Home', icon: 'home', color: '#D89A88', kind: CategoryKind.expense),
  (
    name: 'Bills',
    icon: 'receipt',
    color: '#7A6F68',
    kind: CategoryKind.expense,
  ),
  (name: 'Fun', icon: 'party', color: '#9C5A46', kind: CategoryKind.expense),
  (
    name: 'Transport',
    icon: 'car',
    color: '#2C221E',
    kind: CategoryKind.expense,
  ),
  (name: 'Health', icon: 'heart', color: '#B5513F', kind: CategoryKind.expense),
  (name: 'Gifts', icon: 'gift', color: '#D89A88', kind: CategoryKind.expense),
  (name: 'Salary', icon: 'wallet', color: '#4A6B5D', kind: CategoryKind.income),
  (name: 'Other', icon: 'plus', color: '#7A6F68', kind: CategoryKind.income),
];
