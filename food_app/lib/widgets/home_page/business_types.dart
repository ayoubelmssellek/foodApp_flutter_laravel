import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_app/pages/home/category_details_page.dart';
import 'package:food_app/providers/auth_providers.dart';

class BusinessTypesSection extends ConsumerWidget {
  final String selectedBusinessType;
  final Function(String) onBusinessTypeSelected;

  const BusinessTypesSection({
    super.key,
    required this.selectedBusinessType,
    required this.onBusinessTypeSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businessTypesAsync = ref.watch(businessTypesProvider);

    return businessTypesAsync.when(
      loading: () => SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator(color: Colors.deepOrange)),
      ),
      error: (error, stack) => SizedBox(
        height: 120,
        child: Center(
          child: Text('Error loading business types', style: TextStyle(color: Colors.red)),
        ),
      ),
      data: (result) {
        if (result['success'] != true) {
          return SizedBox(
            height: 120,
            child: Center(child: Text('Failed to load business types', style: TextStyle(color: Colors.red))),
          );
        }

        final backendBusinessTypes = result['data'] as List<dynamic>;

        if (backendBusinessTypes.isEmpty) {
          return SizedBox(
            height: 120,
            child: Center(child: Text('No business types available', style: TextStyle(color: Colors.grey))),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: backendBusinessTypes.map((businessType) {
              final typeName = businessType['type_name'] ?? 'Unknown';
              final isSelected = selectedBusinessType == typeName;

              return GestureDetector(
                onTap: () {
                  onBusinessTypeSelected(typeName);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryDetailsPage(
                        categoryName: typeName,
                        categoryColor: Colors.deepOrange,
                      ),
                    ),
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ✅ مكان الصورة، الآن مجرد Container
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.deepOrange : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? Colors.deepOrange : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '', // هنا غادي تحط الصورة من بعد أو letter
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: 70,
                      child: Text(
                        typeName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? Colors.deepOrange : Colors.grey.shade700,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
