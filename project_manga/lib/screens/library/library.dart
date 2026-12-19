import 'package:flutter/material.dart';
import 'package:project_manga/models/manga.dart';
import 'package:project_manga/screens/catalog/manga_detail.dart';
import 'package:project_manga/services/api_service.dart';
import 'package:project_manga/services/appearance_controller.dart';

class RakBukuPage extends StatefulWidget {
  const RakBukuPage({super.key});

  @override
  State<RakBukuPage> createState() => _RakBukuPageState();
}

class _RakBukuPageState extends State<RakBukuPage> {
  final TextEditingController _searchController = TextEditingController();
  late Future<List<Manga>> _bookmarksFuture;
  String _query = '';

  bool get _isDark => appearanceController.value == 1;
  bool get _isSepia => appearanceController.value == 2;
  Color get _background =>
      _isDark
          ? const Color(0xff101014)
          : _isSepia
          ? const Color(0xfff4ead5)
          : const Color(0xfff7f7f8);
  Color get _surface =>
      _isDark
          ? const Color(0xff1c1c23)
          : _isSepia
          ? const Color(0xfffff8e8)
          : Colors.white;
  Color get _textColor => _isDark ? Colors.white : const Color(0xff24242b);

  @override
  void initState() {
    super.initState();
    _bookmarksFuture = ApiService.getBookmarks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _bookmarksFuture = ApiService.getBookmarks();
    });
  }

  Future<void> _openMangaDetail(Manga manga) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => MangaDetail(manga: manga, recommendations: const []),
      ),
    );
    if (mounted) _reload();
  }

  List<Manga> _filterBookmarks(List<Manga> bookmarks) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return bookmarks;
    return bookmarks
        .where((manga) => manga.title.toLowerCase().contains(query))
        .toList();
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value),
      textInputAction: TextInputAction.search,
      style: TextStyle(color: _textColor),
      decoration: InputDecoration(
        hintText: 'Cari judul manga di Rak Buku...',
        hintStyle: TextStyle(color: _textColor.withValues(alpha: .55)),
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon:
            _query.isEmpty
                ? null
                : IconButton(
                  tooltip: 'Hapus pencarian',
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
        filled: true,
        fillColor: _surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _textColor.withValues(alpha: .1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _textColor.withValues(alpha: .1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xff9a5bea), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: _textColor.withValues(alpha: .4)),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _textColor,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: _textColor.withValues(alpha: .65)),
            ),
            if (action != null) ...[const SizedBox(height: 12), action],
          ],
        ),
      ),
    );
  }

  Widget _buildMangaCard(Manga manga) {
    final subtitle =
        manga.lastChapterNumber == null
            ? ApiService.statusLabel(manga.readStatus)
            : 'Chapter ${manga.lastChapterNumber}';
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openMangaDetail(manga),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: Image.network(
                  manga.cardImageUrl,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.low,
                  errorBuilder:
                      (context, error, stackTrace) => ColoredBox(
                        color: _background,
                        child: Icon(
                          Icons.menu_book_rounded,
                          size: 36,
                          color: _textColor.withValues(alpha: .45),
                        ),
                      ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 9, 11, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    manga.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _textColor.withValues(alpha: .62),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(List<Manga> bookmarks) {
    if (bookmarks.isEmpty) {
      return _buildEmptyState(
        icon: Icons.bookmark_border_rounded,
        title: 'Rak Bukumu masih kosong',
        message: 'Simpan manga dari katalog untuk menemukannya di sini.',
      );
    }

    final filtered = _filterBookmarks(bookmarks);
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _query.trim().isEmpty
                  ? '${bookmarks.length} manga tersimpan'
                  : '${filtered.length} dari ${bookmarks.length} manga',
              style: TextStyle(color: _textColor.withValues(alpha: .65)),
            ),
          ),
        ),
        Expanded(
          child:
              filtered.isEmpty
                  ? _buildEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Manga tidak ditemukan',
                    message: 'Coba kata kunci lain atau hapus pencarian.',
                    action: TextButton.icon(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Tampilkan semua manga'),
                    ),
                  )
                  : GridView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 210,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: .68,
                        ),
                    itemCount: filtered.length,
                    itemBuilder:
                        (context, index) => _buildMangaCard(filtered[index]),
                  ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appearanceController,
      builder: (context, _, _) {
        return Theme(
          data: Theme.of(context).copyWith(
            scaffoldBackgroundColor: _background,
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: const Color(0xff8d4de8),
              surface: _surface,
            ),
            textTheme: Theme.of(context).textTheme.apply(bodyColor: _textColor),
          ),
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Rak Buku'),
              actions: [
                IconButton(
                  tooltip: 'Muat ulang rak buku',
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                    child: Column(
                      children: [
                        _buildSearchField(),
                        const SizedBox(height: 16),
                        Expanded(
                          child: FutureBuilder<List<Manga>>(
                            future: _bookmarksFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState !=
                                  ConnectionState.done) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }
                              if (snapshot.hasError) {
                                return _buildEmptyState(
                                  icon: Icons.cloud_off_rounded,
                                  title: 'Rak buku belum dapat dimuat',
                                  message:
                                      'Periksa koneksi, lalu coba muat ulang.',
                                  action: FilledButton.icon(
                                    onPressed: _reload,
                                    icon: const Icon(Icons.refresh_rounded),
                                    label: const Text('Coba lagi'),
                                  ),
                                );
                              }
                              return _buildResults(
                                snapshot.data ?? const <Manga>[],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
