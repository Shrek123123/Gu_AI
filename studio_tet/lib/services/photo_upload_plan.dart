class PhotoUploadPlan {
  const PhotoUploadPlan({
    required this.id,
    required this.label,
    required this.slotLabels,
    required this.requiresLocation,
  });

  final String id;
  final String label;
  final List<String> slotLabels;
  final bool requiresLocation;

  static const option1 = PhotoUploadPlan(
    id: 'option_1',
    label: 'Đăng 1 ảnh chân dung của bạn + chọn ảnh người mẫu có sẵn của app đã có nền',
    slotLabels: ['Ảnh chân dung có mặt bạn'],
    requiresLocation: true,
  );
  static const option2 = PhotoUploadPlan(
    id: 'option_2',
    label: 'Đăng 2 ảnh của bạn gồm ảnh chân dung + ảnh có phong cảnh (không người mẫu)',
    slotLabels: [
      'Ảnh chân dung có mặt bạn',
      'Ảnh phong cảnh (không người mẫu, chọn dáng ở bước tiếp theo)',
    ],
    requiresLocation: false,
  );
  static const option3 = PhotoUploadPlan(
    id: 'option_3',
    label: 'Đăng 2 ảnh của bạn gồm ảnh chân dung + ảnh có phong cảnh đích kèm người mẫu',
    slotLabels: [
      'Ảnh chân dung có mặt bạn',
      'Ảnh phong cảnh đích kèm người mẫu có dáng',
    ],
    requiresLocation: false,
  );
  static const option4 = PhotoUploadPlan(
    id: 'option_4',
    label: 'Đăng 2 ảnh của bạn gồm ảnh chân dung + ảnh người mẫu (chưa được ghép bối cảnh) + chọn ảnh nền có sẵn của app',
    slotLabels: [
      'Ảnh chân dung có mặt bạn',
      'Ảnh người mẫu theo dáng đích (chưa có phong cảnh)',
    ],
    requiresLocation: true,
  );
  static const option5 = PhotoUploadPlan(
    id: 'option_5',
    label: 'Đăng 3 ảnh của bạn: gồm ảnh chân dung của bạn + ảnh người mẫu (chưa được ghép bối cảnh) + ảnh nền',
    slotLabels: [
      'Ảnh chân dung có mặt bạn',
      'Ảnh người mẫu theo dáng đích (chưa có phong cảnh)',
      'Ảnh nền',
    ],
    requiresLocation: false,
  );

  static const options = <PhotoUploadPlan>[
    option1,
    option2,
    option3,
    option4,
    option5,
  ];
}
