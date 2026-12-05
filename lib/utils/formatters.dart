String formatRupiah(int value) {
  final formatted = value.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );
  return 'Rp $formatted';
}

int parseRupiah(String priceText) {
  return int.tryParse(priceText.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
}
