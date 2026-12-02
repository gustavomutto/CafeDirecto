import '../../domain/entities/app_update.dart';
import '../../domain/repositories/update_repository.dart';
import '../datasources/remote/update_remote_datasource.dart';

class UpdateRepositoryImpl implements UpdateRepository {
  final UpdateRemoteDataSource _remote;
  UpdateRepositoryImpl(this._remote);

  @override
  Future<AppVersionInfo> latest() => _remote.latest();
}
