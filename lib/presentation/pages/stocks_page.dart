import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/debouncer.dart';
import '../../domain/value_objects/stock_query.dart';
import '../bloc/stocks_bloc.dart';
import '../widgets/filter_button.dart';
import '../widgets/stock_list_item.dart';
import '../widgets/stock_list_skeleton.dart';

class StocksPage extends StatefulWidget {
  const StocksPage({super.key});

  @override
  State<StocksPage> createState() => _StocksPageState();
}

class _StocksPageState extends State<StocksPage> {
  final _searchController = TextEditingController();
  final _debouncer = Debouncer();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<StocksBloc>().add(const StocksStarted());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<StocksBloc>().add(const StocksLoadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: BlocConsumer<StocksBloc, StocksState>(
            listenWhen: (previous, current) =>
                previous.errorMessage != current.errorMessage &&
                current.errorMessage != null,
            listener: (context, state) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            },
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.chipFill,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Stock Investments',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SearchField(
                    controller: _searchController,
                    onChanged: (value) {
                      _debouncer.run(() {
                        context
                            .read<StocksBloc>()
                            .add(StocksSearchChanged(value));
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      FilterButton(
                        label: state.country.label,
                        leading: const Icon(
                          Icons.public,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        onTap: () => _showCountrySheet(state.country),
                      ),
                      const SizedBox(width: 12),
                      FilterButton(
                        label: state.compliance.label,
                        onTap: () => _showComplianceSheet(state.compliance),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${state.totalCount} stocks found',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _buildBody(state),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(StocksState state) {
    if (state.status == StocksStatus.loading && state.items.isEmpty) {
      return const StockListSkeleton();
    }

    if (state.status == StocksStatus.failure && state.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                context.read<StocksBloc>().add(const StocksRetry());
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.status == StocksStatus.success && state.items.isEmpty) {
      return const Center(
        child: Text(
          'No stocks found',
          style: TextStyle(
            fontSize: 15,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<StocksBloc>().add(const StocksRefreshed());
      },
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
        separatorBuilder: (_, __) => const Divider(
          color: AppColors.border,
          height: 1,
        ),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          final stock = state.items[index];
          return StockListItem(stock: stock);
        },
      ),
    );
  }

  Future<void> _showComplianceSheet(ComplianceFilter current) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return _FilterSheet<ComplianceFilter>(
          title: 'Compliance',
          current: current,
          options: ComplianceFilter.values,
          labelBuilder: (filter) {
            switch (filter) {
              case ComplianceFilter.all:
                return 'All';
              case ComplianceFilter.compliant:
                return 'Compliant';
              case ComplianceFilter.nonCompliant:
                return 'Non-compliant';
            }
          },
          onSelected: (filter) {
            context.read<StocksBloc>().add(StocksComplianceChanged(filter));
          },
        );
      },
    );
  }

  Future<void> _showCountrySheet(CountryFilter current) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return _FilterSheet<CountryFilter>(
          title: 'Country',
          current: current,
          options: CountryFilter.values,
          labelBuilder: (filter) => filter.label,
          onSelected: (filter) {
            context.read<StocksBloc>().add(StocksCountryChanged(filter));
          },
        );
      },
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final FocusNode _focusNode = FocusNode();
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleTextChanged);
    _focusNode.addListener(_handleFocusChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleTextChanged);
    _focusNode.removeListener(_handleFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    setState(() {});
  }

  void _handleFocusChanged() {
    if (_hasFocus == _focusNode.hasFocus) {
      return;
    }
    setState(() {
      _hasFocus = _focusNode.hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    final showPlaceholder = widget.controller.text.isEmpty && !_hasFocus;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.chipFill,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          TextField(
            focusNode: _focusNode,
            controller: widget.controller,
            onChanged: widget.onChanged,
            textInputAction: TextInputAction.search,
            textAlign: TextAlign.left,
            decoration: const InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
              contentPadding: EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          if (showPlaceholder)
            IgnorePointer(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.search, color: AppColors.textSecondary),
                  SizedBox(width: 6),
                  Text(
                    'Search',
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterSheet<T> extends StatelessWidget {
  const _FilterSheet({
    required this.title,
    required this.current,
    required this.options,
    required this.labelBuilder,
    required this.onSelected,
  });

  final String title;
  final T current;
  final List<T> options;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ...options.map(
              (option) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(labelBuilder(option)),
                trailing: option == current
                    ? const Icon(Icons.check, color: AppColors.positive)
                    : null,
                onTap: () {
                  onSelected(option);
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
