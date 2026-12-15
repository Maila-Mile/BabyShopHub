import '../core/constants/app_colors.dart';
import '../models/product_model.dart';

class DummyDataService {
  DummyDataService._();

  static const String heroBabyImageUrl =
      'https://images.unsplash.com/photo-1519689680058-324335c77eba?auto=format&fit=crop&w=1000&q=80';

  static const String promoBannerImageUrl =
      'https://images.unsplash.com/photo-1522771930-78848d9293e8?auto=format&fit=crop&w=900&q=80';

  static const List<CategoryModel> categories = [
    CategoryModel(
      id: 'baby_boy',
      title: 'Baby Boy',
      subtitle: 'Dapper & Comfy Sets',
      imageUrl:
      'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?auto=format&fit=crop&w=700&q=80',
      cardTint: AppColors.lightBlue,
    ),
    CategoryModel(
      id: 'baby_girl',
      title: 'Baby Girl',
      subtitle: 'Frills, Dresses & Bow Sets',
      imageUrl:
      'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?auto=format&fit=crop&w=700&q=80',
      cardTint: AppColors.babyPink,
    ),
    CategoryModel(
      id: 'newborn',
      title: 'Newborn',
      subtitle: '0–12M Organic Essentials',
      imageUrl:
      'https://images.unsplash.com/photo-1555252333-9f8e92e65df9?auto=format&fit=crop&w=700&q=80',
      cardTint: AppColors.warmCream,
    ),
    CategoryModel(
      id: 'accessories',
      title: 'Accessories',
      subtitle: 'Booties, Bibs & Nursery',
      imageUrl:
      'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?auto=format&fit=crop&w=700&q=80',
      cardTint: AppColors.subtleLavender,
    ),
  ];

  static const List<ProductModel> products = [
    ProductModel(
      id: 'p1',
      name: 'Blossom Ruffle Cotton Frock Set',
      category: 'Baby Girl',
      currentPricePkr: 2450,
      originalPricePkr: 3200,
      rating: 4.9,
      reviewCount: 128,
      imageUrl:
      'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?auto=format&fit=crop&w=700&q=80',
      description:
      'Breathable 100% combed cotton ruffle frock paired with matching bloomers and soft elastic headband.',
      sizes: ['3-6M', '6-12M', '12-18M', '18-24M'],
    ),
    ProductModel(
      id: 'p2',
      name: 'Royal Prince Suspender Romper',
      category: 'Baby Boy',
      currentPricePkr: 2890,
      originalPricePkr: 3600,
      rating: 4.8,
      reviewCount: 94,
      imageUrl:
      'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?auto=format&fit=crop&w=700&q=80',
      description:
      'Tailored soft-weave romper with detachable bow tie, gentle snap closures, and breathable linen-cotton blend.',
      sizes: ['3-6M', '6-12M', '12-18M', '2-3Y'],
    ),
    ProductModel(
      id: 'p3',
      name: 'Cloud-Soft Organic Newborn Swaddle Set',
      category: 'Newborn',
      currentPricePkr: 1950,
      originalPricePkr: 2600,
      rating: 5.0,
      reviewCount: 210,
      imageUrl:
      'https://images.unsplash.com/photo-1555252333-9f8e92e65df9?auto=format&fit=crop&w=700&q=80',
      description:
      'Hypoallergenic bamboo-cotton muslin swaddle wrap with matching knotted beanie for delicate newborn skin.',
      sizes: ['0-3M', '3-6M'],
    ),
    ProductModel(
      id: 'p4',
      name: 'Velvet Bow Crib Booties & Mittens',
      category: 'Accessories',
      currentPricePkr: 1150,
      originalPricePkr: 1550,
      rating: 4.7,
      reviewCount: 76,
      imageUrl:
      'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?auto=format&fit=crop&w=700&q=80',
      description:
      'Non-slip soft sole boutique booties with scratch-free mittens crafted in plush pastel cotton.',
      sizes: ['0-6M', '6-12M'],
    ),
    ProductModel(
      id: 'p5',
      name: 'Pastel Floral Smocked Party Dress',
      category: 'Baby Girl',
      currentPricePkr: 3190,
      originalPricePkr: 4100,
      rating: 4.9,
      reviewCount: 152,
      imageUrl:
      'https://images.unsplash.com/photo-1522771930-78848d9293e8?auto=format&fit=crop&w=700&q=80',
      description:
      'Hand-smocked bodice dress with delicate floral embroidery and ultra-soft cotton voile lining.',
      sizes: ['6-12M', '12-18M', '18-24M', '2-3Y'],
    ),
    ProductModel(
      id: 'p6',
      name: 'Cozy Knit Teddy Bear Cardigan Set',
      category: 'Baby Boy',
      currentPricePkr: 3450,
      originalPricePkr: 4300,
      rating: 4.8,
      reviewCount: 83,
      imageUrl:
      'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?auto=format&fit=crop&w=700&q=80',
      description:
      'Chunky-knit lightweight cotton cardigan with wooden buttons and matching footed knit trousers.',
      sizes: ['3-6M', '6-12M', '12-18M'],
    ),
    ProductModel(
      id: 'p7',
      name: '5-Piece Hospital Coming-Home Layette',
      category: 'Newborn',
      currentPricePkr: 3750,
      originalPricePkr: 4800,
      rating: 4.9,
      reviewCount: 189,
      imageUrl:
      'https://images.unsplash.com/photo-1544126592-807ade215a0b?auto=format&fit=crop&w=700&q=80',
      description:
      'Complete newborn gift bundle including wrap bodysuit, footed pants, cap, bib, and receiving blanket.',
      sizes: ['Newborn', '0-3M'],
    ),
    ProductModel(
      id: 'p8',
      name: 'Plush Bunny Nursery Toy & Teether Ring',
      category: 'Accessories',
      currentPricePkr: 1490,
      originalPricePkr: 1990,
      rating: 4.8,
      reviewCount: 112,
      imageUrl:
      'https://images.unsplash.com/photo-1596461404969-9ae70f2830c1?auto=format&fit=crop&w=700&q=80',
      description:
      'BPA-free natural beechwood teething ring paired with an organic plush bunny rattle.',
      sizes: ['One Size'],
    ),
  ];
}