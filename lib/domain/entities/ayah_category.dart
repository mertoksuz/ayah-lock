/// Ayah categories for filtered browsing.
/// All categories are free and available to everyone.
enum AyahCategory {
  hope('Umut', 'Hope', '🌅'),
  patience('Sabır', 'Patience', '🌿'),
  gratitude('Şükür', 'Gratitude', '🤲'),
  mercy('Rahmet', 'Mercy', '💚'),
  faith('İman', 'Faith', '⭐'),
  prayer('Dua', 'Prayer', '🕌'),
  guidance('Hidayet', 'Guidance', '🌟'),
  forgiveness('Bağışlama', 'Forgiveness', '🕊️'),
  paradise('Cennet', 'Paradise', '🌴'),
  sustenance('Rızık', 'Sustenance', '🌾'),
  family('Aile', 'Family', '👨‍👩‍👧‍👦'),
  knowledge('İlim', 'Knowledge', '📖');

  const AyahCategory(
    this.nameTR,
    this.nameEN,
    this.emoji,
  );

  final String nameTR;
  final String nameEN;
  final String emoji;
}
