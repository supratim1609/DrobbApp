import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FilterScreen extends StatefulWidget {
  @override
  _FilterScreenState createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  // Selected filters
  String? _selectedCategory;
  String? _selectedPriceRange;
  List<String> selectedBrands = [];
  List<String> selectedColors = [];
  List<String> selectedSizes = [];
  List<String> selectedMaterials = [];
  List<String> selectedMenSubcategories = [];
  List<String> selectedWomenSubcategories = [];

  // Filter options
  final Map<String, List<String>> filterOptions = {
    'Price': [
      'Under 10k',
      '10k to 20k',
      '20k to 30k',
      '30k to 40k',
      '40k to 50k',
      'Above 50k'
    ],
    'Brands': [
      'Nike',
      'Adidas',
      'Zara',
      'H&M',
      'Levi\'s',
      'Gucci',
      'Puma',
      'Louis Vuitton',
    ],
    'Color': [
      'Black',
      'White',
      'Beige',
      'Grey',
      'Navy Blue',
      'Sky Blue',
      'Olive Green',
      'Brown',
      'Maroon',
      'Pastel',
      'Pink',
      'Red',
      'Yellow',
    ],
    'Size': [
      'XS (Extra Small)',
      'S (Small)',
      'M (Medium)',
      'L (Large)',
      'XL (Extra Large)',
      'XXL (Double Extra Large)',
      '3XL and above',
    ],
    'Material': [
      'Cotton',
      'Polyester',
      'Silk',
      'Wool',
      'Linen',
      'Denim',
      'Rayon',
      'Nylon',
      'Leather',
      'Spandex',
    ],
  };

  // Men and Women subcategories
  final Map<String, List<String>> menSubcategories = {
    'Tops': [
      'T-Shirts',
      'Shirts (Casual/Formal)',
      'Polos',
      'Sweatshirts',
      'Hoodies',
    ],
    'Bottoms': [
      'Jeans',
      'Trousers',
      'Chinos',
      'Joggers',
      'Shorts',
      'Cargo Pants'
    ],
    'Ethnic & Occasion Wear': [
      'Kurtas',
      'Nehru Jackets',
      'Sherwanis',
      'Indo-Western Sets',
      'Pathani Suits'
    ],
    'Outerwear': [
      'Jackets',
      'Blazers',
      'Coats',
      'Bomber Jackets',
      'Windcheaters'
    ],
    'Innerwear & Loungewear': [
      'Boxers',
      'Briefs',
      'Vests',
      'Pyjamas',
      'Loungewear Sets',
      'Thermal Wear'
    ],
    'Activewear': [
      'Gym T-Shirts',
      'Track Pants',
      'Running Shorts',
      'Sports Jackets'
    ],
  };

  final Map<String, List<String>> womenSubcategories = {
    'Tops': [
      'T-Shirts',
      'Crop Tops',
      'Shirts & Blouses',
      'Tunics',
      'Camisoles & Tanks',
      'Sweatshirts & Hoodies'
    ],
    'Bottoms': [
      'Jeans',
      'Trousers',
      'Leggings',
      'Palazzos',
      'Skirts',
      'Shorts'
    ],
    'Dresses & Jumpsuits': [
      'Mini Dresses',
      'Midi Dresses',
      'Maxi Dresses',
      'Bodycon',
      'Jumpsuits & Playsuits'
    ],
    'Ethnic & Occasion Wear': [
      'Kurtis',
      'Salwar Suits',
      'Sarees',
      'Lehengas',
      'Gowns',
      'Ethnic Sets',
      'Dupattas & Shawls'
    ],
    'Outerwear': ['Jackets', 'Shrugs', 'Blazers', 'Capes', 'Coats'],
    'Activewear': [
      'Sports Bras',
      'Gym T-Shirts',
      'Leggings & Tights',
      'Tracksuits',
      'Yoga Pants'
    ],
  };

  void _applyFilters() {
    Navigator.pop(context, {
      'priceRange': _selectedPriceRange,
      'brands': selectedBrands,
      'colors': selectedColors,
      'sizes': selectedSizes,
      'materials': selectedMaterials,
      'menSubcategories': selectedMenSubcategories,
      'womenSubcategories': selectedWomenSubcategories,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Filters',
            style: GoogleFonts.montserrat(
                color: Colors.black,
                fontWeight: FontWeight.w500,
                fontSize: 24)),
        actions: [
          IconButton(
            icon: Icon(Icons.clear),
            onPressed: () => Navigator.pop(context),
          ),
          IconButton(
            icon: Icon(Icons.check),
            onPressed: _applyFilters,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Left Side: Main Filters
            Expanded(
              flex: 2,
              child: ListView(
                children: [
                  _buildFilterCategory('Price'),
                  _buildFilterCategory('Men'),
                  _buildFilterCategory('Women'),
                  _buildFilterCategory('Brands'),
                  _buildFilterCategory('Color'),
                  _buildFilterCategory('Size & Fit'),
                  _buildFilterCategory('Material'),
                ],
              ),
            ),

            // Right Side: Sub-Filters
            const SizedBox(width: 16),
            Expanded(
              flex: 3,
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                },
                child: _buildSubFilters(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterCategory(String title) {
    return ListTile(
      title: Text(
        title,
        style: GoogleFonts.montserrat(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: _selectedCategory == title ? Color(0xFF550970) : Colors.black,
        ),
      ),
      onTap: () {
        setState(() {
          _selectedCategory = title;
        });
      },
    );
  }

  Widget _buildSubFilters() {
    if (_selectedCategory == 'Price') {
      return Column(
        children: filterOptions['Price']!.map((option) {
          return RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: _selectedPriceRange,
            onChanged: (value) {
              setState(() {
                _selectedPriceRange = value;
              });
            },
          );
        }).toList(),
      );
    } else if (_selectedCategory == 'Men') {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: menSubcategories.keys.map((subcategory) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    subcategory,
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ...menSubcategories[subcategory]!.map((item) {
                  return CheckboxListTile(
                    title:
                        Text(item, style: GoogleFonts.montserrat(fontSize: 14)),
                    value: selectedMenSubcategories.contains(item),
                    onChanged: (value) {
                      setState(() {
                        if (value!) {
                          selectedMenSubcategories.add(item);
                        } else {
                          selectedMenSubcategories.remove(item);
                        }
                      });
                    },
                  );
                }).toList(),
              ],
            );
          }).toList(),
        ),
      );
    } else if (_selectedCategory == 'Women') {
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: womenSubcategories.keys.map((subcategory) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    subcategory,
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ...womenSubcategories[subcategory]!.map((item) {
                  return CheckboxListTile(
                    title:
                        Text(item, style: GoogleFonts.montserrat(fontSize: 14)),
                    value: selectedWomenSubcategories.contains(item),
                    onChanged: (value) {
                      setState(() {
                        if (value!) {
                          selectedWomenSubcategories.add(item);
                        } else {
                          selectedWomenSubcategories.remove(item);
                        }
                      });
                    },
                  );
                }).toList(),
              ],
            );
          }).toList(),
        ),
      );
    } else if (_selectedCategory == 'Brands') {
      return Column(
        children: filterOptions['Brands']!.map((brand) {
          return CheckboxListTile(
            title: Text(brand),
            value: selectedBrands.contains(brand),
            onChanged: (value) {
              setState(() {
                if (value!) {
                  selectedBrands.add(brand);
                } else {
                  selectedBrands.remove(brand);
                }
              });
            },
          );
        }).toList(),
      );
    } else if (_selectedCategory == 'Color') {
      return Column(
        children: filterOptions['Color']!.map((color) {
          return CheckboxListTile(
            title: Text(color),
            value: selectedColors.contains(color),
            onChanged: (value) {
              setState(() {
                if (value!) {
                  selectedColors.add(color);
                } else {
                  selectedColors.remove(color);
                }
              });
            },
          );
        }).toList(),
      );
    } else if (_selectedCategory == 'Size & Fit') {
      return Column(
        children: filterOptions['Size']!.map((size) {
          return CheckboxListTile(
            title: Text(size),
            value: selectedSizes.contains(size),
            onChanged: (value) {
              setState(() {
                if (value!) {
                  selectedSizes.add(size);
                } else {
                  selectedSizes.remove(size);
                }
              });
            },
          );
        }).toList(),
      );
    } else if (_selectedCategory == 'Material') {
      return Column(
        children: filterOptions['Material']!.map((material) {
          return CheckboxListTile(
            title: Text(material),
            value: selectedMaterials.contains(material),
            onChanged: (value) {
              setState(() {
                if (value!) {
                  selectedMaterials.add(material);
                } else {
                  selectedMaterials.remove(material);
                }
              });
            },
          );
        }).toList(),
      );
    } else {
      return Container();
    }
  }
}
