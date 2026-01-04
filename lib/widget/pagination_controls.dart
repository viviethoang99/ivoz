import 'package:flutter/material.dart';

class PaginationControls extends StatelessWidget {
  final int currentPage;
  final int totalPage;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final Function(int) onGoToPage;

  const PaginationControls({
    super.key,
    required this.currentPage,
    required this.totalPage,
    this.onPrevious,
    this.onNext,
    required this.onGoToPage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous button
          ElevatedButton.icon(
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left, size: 20),
            label: const Text('Previous'),
            style: ElevatedButton.styleFrom(
              backgroundColor: onPrevious != null
                  ? Colors.blue
                  : Colors.grey.shade300,
              foregroundColor: onPrevious != null
                  ? Colors.white
                  : Colors.grey.shade600,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(0, 36),
            ),
          ),

          // Page numbers
          Expanded(
            child: Center(
              child: Wrap(
                spacing: 4,
                alignment: WrapAlignment.center,
                children: _buildPageNumbers(),
              ),
            ),
          ),

          // Next button
          ElevatedButton.icon(
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right, size: 20),
            label: const Text('Next'),
            style: ElevatedButton.styleFrom(
              backgroundColor: onNext != null
                  ? Colors.blue
                  : Colors.grey.shade300,
              foregroundColor: onNext != null
                  ? Colors.white
                  : Colors.grey.shade600,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(0, 36),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPageNumbers() {
    final List<Widget> pageButtons = [];

    // Always show first page
    pageButtons.add(_buildPageButton(1));

    if (totalPage <= 7) {
      // Show all pages if total is 7 or less
      for (int i = 2; i <= totalPage; i++) {
        pageButtons.add(_buildPageButton(i));
      }
    } else {
      // Show ellipsis for larger page counts
      if (currentPage > 3) {
        pageButtons.add(_buildEllipsis());
      }

      int start = (currentPage - 1).clamp(2, totalPage - 4);
      int end = (currentPage + 1).clamp(5, totalPage - 1);

      for (int i = start; i <= end; i++) {
        pageButtons.add(_buildPageButton(i));
      }

      if (currentPage < totalPage - 2) {
        pageButtons.add(_buildEllipsis());
      }

      // Always show last page
      pageButtons.add(_buildPageButton(totalPage));
    }

    return pageButtons;
  }

  Widget _buildPageButton(int page) {
    final isCurrentPage = page == currentPage;

    return InkWell(
      onTap: isCurrentPage ? null : () => onGoToPage(page),
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isCurrentPage ? Colors.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isCurrentPage ? Colors.blue : Colors.grey.shade300,
          ),
        ),
        child: Text(
          '$page',
          style: TextStyle(
            fontSize: 14,
            fontWeight: isCurrentPage ? FontWeight.bold : FontWeight.normal,
            color: isCurrentPage ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildEllipsis() {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      child: Text(
        '...',
        style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
      ),
    );
  }
}
