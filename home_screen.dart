// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pdf_document.dart';
import '../services/firestore_service.dart';
import '../widgets/pdf_card.dart';
import '../widgets/pdf_card_shimmer.dart';
import '../widgets/search_bar_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  String _searchQuery = '';
  bool _hasSearched = false;

  Stream<List<PdfDocument>> get _currentStream {
    if (_searchQuery.isEmpty) {
      return _firestoreService.getAllPdfs();
    }
    return _firestoreService.searchByTagStream(_searchQuery);
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query.trim().toLowerCase();
      _hasSearched = _searchQuery.isNotEmpty;
    });
  }

  void _onClear() {
    setState(() {
      _searchQuery = '';
      _hasSearched = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWide ? 720 : double.infinity),
            child: CustomScrollView(
              slivers: [
                // AppBar personalizado
                SliverAppBar(
                  floating: true,
                  snap: true,
                  backgroundColor: colorScheme.surface,
                  surfaceTintColor: Colors.transparent,
                  expandedHeight: 130,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.folder_open_rounded,
                                  color: colorScheme.primary,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Biblioteca PDF',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  Text(
                                    'Encuentra documentos por etiqueta',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SearchBarWidget(
                            onSearch: _onSearch,
                            onClear: _onClear,
                            initialValue: _searchQuery,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Resultados
                StreamBuilder<List<PdfDocument>>(
                  stream: _currentStream,
                  builder: (context, snapshot) {
                    // Loading
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, __) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: const PdfCardShimmer(),
                            ),
                            childCount: 5,
                          ),
                        ),
                      );
                    }

                    // Error
                    if (snapshot.hasError) {
                      return SliverFillRemaining(
                        child: _buildErrorState(snapshot.error.toString()),
                      );
                    }

                    final docs = snapshot.data ?? [];

                    // Vacío
                    if (docs.isEmpty) {
                      return SliverFillRemaining(
                        child: _buildEmptyState(),
                      );
                    }

                    // Lista
                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index == 0) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 12, left: 4),
                                    child: Text(
                                      _searchQuery.isEmpty
                                          ? '${docs.length} documento${docs.length != 1 ? 's' : ''}'
                                          : '${docs.length} resultado${docs.length != 1 ? 's' : ''} para "$_searchQuery"',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color:
                                                colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                  PdfCard(document: docs[0]),
                                ],
                              );
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: PdfCard(document: docs[index]),
                            );
                          },
                          childCount: docs.length,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _hasSearched
                    ? Icons.search_off_rounded
                    : Icons.inbox_rounded,
                size: 40,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _hasSearched
                  ? 'Sin resultados'
                  : 'No hay documentos',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              _hasSearched
                  ? 'No se encontraron PDFs con la etiqueta\n"$_searchQuery"'
                  : 'Agrega PDFs desde Firebase Console\no la app de administración',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded,
                size: 56, color: colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'Error al cargar',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.error,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.tonal(
              onPressed: () => setState(() {}),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
