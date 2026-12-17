import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/store_model.dart';
import '../navigation/app_routes.dart';

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<IkapiStoreModel>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _Hero(),
        const SizedBox(height: 10),
        Card(
          color: const Color(0xfff5f6ff),
          child: ListTile(
            leading: const Icon(
              Icons.favorite_outline,
              color: Color(0xff673de6),
            ),
            title: Text('${model.favoriteIds.length} buku tersimpan'),
            subtitle: Text('${model.cartCount} buku di keranjang'),
          ),
        ),
        const Text(
          'Rekomendasi Buku',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...demoBooks.take(4).map((book) => _BookTile(book: book)),
      ],
    );
  }
}

class KatalogPage extends StatelessWidget {
  const KatalogPage({super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    child: Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(18, 16, 18, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Katalog Buku Digital',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const TabBar(
          tabs: [
            Tab(text: 'Semua'),
            Tab(text: 'Sastra'),
            Tab(text: 'Pendidikan'),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              _BookList(books: demoBooks),
              _BookList(
                books: demoBooks.where((b) => b.category == 'Sastra').toList(),
              ),
              _BookList(
                books: demoBooks
                    .where((b) => b.category == 'Pendidikan')
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _BookList extends StatelessWidget {
  const _BookList({required this.books});
  final List<Book> books;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(12),
    children: books.map((book) => _BookTile(book: book)).toList(),
  );
}

class _BookTile extends StatelessWidget {
  const _BookTile({required this.book});
  final Book book;
  @override
  Widget build(BuildContext context) {
    final fav = context.watch<IkapiStoreModel>().isFavorite(book.id);
    return Card(
      color: Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: SizedBox(width: 54, child: BookCover(book: book)),
        title: Text(
          book.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${book.author}\n${rupiah(book.price)}'),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: fav ? 'Hapus dari favorit' : 'Simpan favorit',
          icon: Icon(
            fav ? Icons.favorite : Icons.favorite_border,
            color: fav ? const Color(0xff673de6) : null,
          ),
          onPressed: () =>
              context.read<IkapiStoreModel>().toggleFavorite(book.id),
        ),
        onTap: () async {
          final result = await Navigator.pushNamed(
            context,
            AppRoutes.detail,
            arguments: book,
          );
          if (context.mounted && result != null)
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(result.toString())));
        },
      ),
    );
  }
}

class DetailBukuPage extends StatefulWidget {
  const DetailBukuPage({super.key, required this.book});
  final Book book;
  @override
  State<DetailBukuPage> createState() => _DetailBukuPageState();
}

class _DetailBukuPageState extends State<DetailBukuPage> {
  bool loading = false;
  Future<void> add() async {
    setState(() => loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    context.read<IkapiStoreModel>().addToCart(widget.book.id);
    Navigator.pop(context, '${widget.book.title} ditambahkan ke keranjang.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail Buku')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: SizedBox(width: 170, child: BookCover(book: widget.book)),
        ),
        const SizedBox(height: 18),
        Text(
          widget.book.title,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(
          '${widget.book.author} • ${widget.book.publisher}',
          style: const TextStyle(color: Color(0xff62636b)),
        ),
        const SizedBox(height: 12),
        Text(widget.book.summary),
        const SizedBox(height: 12),
        Text(
          rupiah(widget.book.price),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: loading ? null : add,
          icon: loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.shopping_bag_outlined),
          label: Text(loading ? 'Menambahkan...' : 'Tambah ke Keranjang'),
        ),
      ],
    ),
  );
}

class FavoritPage extends StatelessWidget {
  const FavoritPage({super.key});
  @override
  Widget build(BuildContext context) => Consumer<IkapiStoreModel>(
    builder: (context, model, _) => ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Favorit Saya',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (model.favorites.isEmpty)
          const Card(
            child: ListTile(
              title: Text('Belum ada buku favorit'),
              subtitle: Text('Tekan ikon hati pada buku untuk menyimpannya.'),
            ),
          ),
        ...model.favorites.map((book) => _BookTile(book: book)),
        const SizedBox(height: 16),
        Text('Keranjang: ${model.cartCount} buku'),
      ],
    ),
  );
}

class KeranjangPage extends StatelessWidget {
  const KeranjangPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Keranjang')),
    body: Consumer<IkapiStoreModel>(
      builder: (context, model, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (model.cart.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Text('Keranjang masih kosong.'),
              ),
            ),
          ...model.cart.entries.map((entry) {
            final book = bookById(entry.key);
            return Card(
              child: ListTile(
                title: Text(book.title),
                subtitle: Text('${rupiah(book.price)} • jumlah ${entry.value}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () =>
                      context.read<IkapiStoreModel>().removeFromCart(entry.key),
                ),
              ),
            );
          }),
        ],
      ),
    ),
  );
}

class InformasiPage extends StatelessWidget {
  const InformasiPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tentang IKAPI')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Katalog contoh untuk penerbit dan pembaca IKAPI Jawa Barat. Data buku pada demo ini bersifat ilustratif.',
        ),
      ),
    ),
  );
}

class RuteTidakDikenal extends StatelessWidget {
  const RuteTidakDikenal({super.key, required this.nama});
  final String nama;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Halaman tidak ditemukan')),
    body: Center(child: Text('Rute $nama belum terdaftar.')),
  );
}

class _Hero extends StatelessWidget {
  const _Hero();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: const Color(0xfff5f6ff),
      borderRadius: BorderRadius.circular(22),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bacaan pilihan dari Jawa Barat',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text(
          'Jelajahi karya digital dari penerbit anggota IKAPI Jawa Barat.',
          style: TextStyle(color: Color(0xff62636b)),
        ),
        SizedBox(height: 12),
        Text(
          'DATA KATALOG CONTOH',
          style: TextStyle(
            color: Color(0xff673de6),
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ],
    ),
  );
}
