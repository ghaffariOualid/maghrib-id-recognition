import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import 'features/ktp_ocr/data/datasource/ktp_ocr_datasource.dart';
import 'features/ktp_ocr/data/datasource/moroccan_ocr_datasource_impl.dart';
import 'features/ktp_ocr/data/repository/ktp_ocr_repository_impl.dart';
import 'features/ktp_ocr/domain/repository/ktp_ocr_repository.dart';
import 'features/ktp_ocr/domain/usecases/ktp_ocr_usecase.dart';
import 'features/ktp_ocr/presentation/bloc/ktp_ocr_cubit.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //cubit
  sl.registerFactory(() => KtpOcrCubit(ktpOcrUseCase: sl()));
  //datasource
  sl.registerLazySingleton<MoroccanOcrDataSourceImpl>(
      () => MoroccanOcrDataSourceImpl(textRecognizer: sl()));
  sl.registerLazySingleton<KtpOcrDataSource>(
      () => sl<MoroccanOcrDataSourceImpl>());
  //repository
  sl.registerLazySingleton<KtpOcrRepository>(
      () => KtpOcrRepositoryImpl(ktpOcrDataSource: sl()));
  //usecases
  sl.registerLazySingleton(() => KtpOcrUseCase(ktpOcrRepository: sl()));
  //image picker
  sl.registerLazySingleton(() => ImagePicker());
  //text recognizer
  sl.registerLazySingleton(() => TextRecognizer());
}
