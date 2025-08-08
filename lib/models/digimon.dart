class Digimon {
  final String name;
  final String image;
  final List<String> levels;
  final List<String> attributes;
  final List<String> types;

  Digimon({
    required this.name,
    required this.image,
    required this.levels,
    required this.attributes,
    required this.types,
  });

  factory Digimon.fromJson(Map<String, dynamic> json) {
    List<String> parseLevels(dynamic levelData) {
      if (levelData is List) {
        return levelData.map((level) {
          if (level is Map<String, dynamic> && level['level'] != null) {
            return level['level'].toString();
          }
          return level.toString();
        }).toList();
      }
      return [];
    }

    List<String> parseAttributes(dynamic attributeData) {
      if (attributeData is List) {
        return attributeData.map((attr) {
          if (attr is Map<String, dynamic> && attr['attribute'] != null) {
            return attr['attribute'].toString();
          }
          return attr.toString();
        }).toList();
      }
      return [];
    }

    List<String> parseTypes(dynamic typeData) {
      if (typeData is List) {
        return typeData.map((type) {
          if (type is Map<String, dynamic> && type['type'] != null) {
            return type['type'].toString();
          }
          return type.toString();
        }).toList();
      }
      return [];
    }

    String parseImage(dynamic imageData) {
      if (imageData is List && imageData.isNotEmpty) {
        final firstImage = imageData.first;
        if (firstImage is Map<String, dynamic> && firstImage['href'] != null) {
          return firstImage['href'].toString();
        }
      } else if (imageData is String) {
        return imageData;
      }
      return '';
    }

    return Digimon(
      name: json['name']?.toString() ?? '',
      image: parseImage(json['images']),
      levels: parseLevels(json['levels']),
      attributes: parseAttributes(json['attributes']),
      types: parseTypes(json['types']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'image': image,
      'levels': levels,
      'attributes': attributes,
      'types': types,
    };
  }
}