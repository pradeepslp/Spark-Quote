import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/quote.dart';
import '../providers/quote_provider.dart';
import '../services/database_helper.dart';
import '../utils/constants.dart';

class ManageQuotesScreen extends StatefulWidget {
  const ManageQuotesScreen({super.key});

  @override
  State<ManageQuotesScreen> createState() => _ManageQuotesScreenState();
}

class _ManageQuotesScreenState extends State<ManageQuotesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Reset search query on screen initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<QuoteProvider>(context, listen: false).setSearchQuery('');
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showQuoteFormBottomSheet(BuildContext context, {Quote? quoteToEdit}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QuoteFormBottomSheet(quoteToEdit: quoteToEdit),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuoteProvider>(context);
    final isDark = provider.isDarkMode;
    final quotesList = provider.filteredQuotes;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? AppColors.onBackgroundDark : AppColors.primaryLight,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Manage Quotes',
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.onBackgroundDark : AppColors.primaryLight,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input Container
            Padding(
              padding: const EdgeInsets.all(AppPaddings.md),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => provider.setSearchQuery(value),
                  style: TextStyle(
                    color: isDark ? AppColors.onBackgroundDark : AppColors.onBackgroundLight,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search quotes or authors...',
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: isDark ? Colors.grey[400] : AppColors.primaryLight,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, color: Colors.grey),
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppPaddings.md,
                      vertical: AppPaddings.md,
                    ),
                  ),
                ),
              ),
            ),
            // Quotes List
            Expanded(
              child: quotesList.isEmpty
                  ? Center(
                      child: Text(
                        _searchController.text.isEmpty
                            ? 'No quotes available.'
                            : 'No quotes match your search.',
                        style: const TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(
                        left: AppPaddings.md,
                        right: AppPaddings.md,
                        bottom: 80, // Space for FAB
                      ),
                      itemCount: quotesList.length,
                      itemBuilder: (context, index) {
                        final quote = quotesList[index];
                        return Dismissible(
                          key: ValueKey<int>(quote.id!),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            alignment: Alignment.centerRight,
                            child: const Icon(
                              Icons.delete_sweep_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          confirmDismiss: (direction) async {
                            return await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
                                title: const Text('Delete Quote'),
                                content: const Text('Are you sure you want to delete this quote?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                                  ),
                                ],
                              ),
                            );
                          },
                          onDismissed: (direction) async {
                            final deletedQuote = quote;
                            await provider.deleteQuote(quote.id!);

                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).clearSnackBars();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Quote deleted successfully'),
                                behavior: SnackBarBehavior.floating,
                                action: SnackBarAction(
                                  label: 'UNDO',
                                  textColor: Colors.purpleAccent,
                                  onPressed: () async {
                                    await DatabaseHelper.instance.insertQuote(deletedQuote);
                                    await provider.loadQuotes();
                                  },
                                ),
                              ),
                            );
                          },
                          child: Card(
                            elevation: 0,
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            color: isDark ? AppColors.surfaceDark : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.04),
                              ),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _showQuoteFormBottomSheet(context, quoteToEdit: quote),
                              child: Padding(
                                padding: const EdgeInsets.all(AppPaddings.md),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.format_quote_rounded,
                                          color: isDark ? Colors.purpleAccent : AppColors.primaryLight,
                                          size: 24,
                                        ),
                                        const SizedBox(width: AppPaddings.sm),
                                        Expanded(
                                          child: Text(
                                            quote.quote,
                                            style: GoogleFonts.outfit(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              color: isDark ? AppColors.onBackgroundDark : AppColors.onBackgroundLight,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppPaddings.sm),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(left: 32),
                                          child: Text(
                                            '— ${quote.author}',
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              fontStyle: FontStyle.italic,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            // Favorite indicators inside list
                                            Icon(
                                              quote.isFavorite
                                                  ? Icons.favorite_rounded
                                                  : Icons.favorite_border_rounded,
                                              color: quote.isFavorite ? Colors.redAccent : Colors.grey,
                                              size: 18,
                                            ),
                                            const SizedBox(width: AppPaddings.sm),
                                            const Icon(
                                              Icons.chevron_right_rounded,
                                              color: Colors.grey,
                                              size: 20,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showQuoteFormBottomSheet(context),
        backgroundColor: isDark ? AppColors.primaryDark : AppColors.primaryLight,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}

/// Bottom Sheet containing the Quote add/edit form with interactive validations.
class QuoteFormBottomSheet extends StatefulWidget {
  final Quote? quoteToEdit;

  const QuoteFormBottomSheet({super.key, this.quoteToEdit});

  @override
  State<QuoteFormBottomSheet> createState() => _QuoteFormBottomSheetState();
}

class _QuoteFormBottomSheetState extends State<QuoteFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _quoteController;
  late TextEditingController _authorController;

  bool get isEditing => widget.quoteToEdit != null;

  @override
  void initState() {
    super.initState();
    _quoteController = TextEditingController(text: widget.quoteToEdit?.quote ?? '');
    _authorController = TextEditingController(text: widget.quoteToEdit?.author ?? '');
  }

  @override
  void dispose() {
    _quoteController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<QuoteProvider>(context, listen: false);
    final quoteText = _quoteController.text.trim();
    final authorText = _authorController.text.trim();

    if (isEditing) {
      final updatedQuote = widget.quoteToEdit!.copyWith(
        quote: quoteText,
        author: authorText,
      );
      provider.updateQuote(updatedQuote);
    } else {
      provider.addQuote(quoteText, authorText);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuoteProvider>(context, listen: false);
    final isDark = provider.isDarkMode;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 15,
              offset: const Offset(0, -4),
            )
          ],
        ),
        padding: const EdgeInsets.all(AppPaddings.lg),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Pull bar indicator
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppPaddings.md),
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                isEditing ? 'Edit Quote' : 'Add New Quote',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.onBackgroundDark : AppColors.onBackgroundLight,
                ),
              ),
              const SizedBox(height: AppPaddings.md),
              TextFormField(
                controller: _quoteController,
                maxLines: 4,
                style: TextStyle(
                  color: isDark ? AppColors.onBackgroundDark : AppColors.onBackgroundLight,
                ),
                decoration: InputDecoration(
                  labelText: 'Quote Text',
                  labelStyle: const TextStyle(color: Colors.grey),
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
                      width: 2,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Quote text cannot be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppPaddings.md),
              TextFormField(
                controller: _authorController,
                style: TextStyle(
                  color: isDark ? AppColors.onBackgroundDark : AppColors.onBackgroundLight,
                ),
                decoration: InputDecoration(
                  labelText: 'Author',
                  labelStyle: const TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
                      width: 2,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Author name cannot be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppPaddings.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: AppPaddings.md),
                  ElevatedButton(
                    onPressed: _saveForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? AppColors.primaryDark : AppColors.primaryLight,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppPaddings.lg,
                        vertical: AppPaddings.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(isEditing ? 'Update' : 'Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
