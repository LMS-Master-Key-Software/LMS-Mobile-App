import 'package:cources/src/imports/imports.dart';
import 'package:cources/src/features/auth/data/repositories/account_state_repository.dart';

/// Mandatory server-confirmed profile step. Empty location fields are allowed.
class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key, this.repository});

  final AccountStateRepository? repository;

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _address = TextEditingController();
  final _country = TextEditingController();
  final _city = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _address.dispose();
    _country.dispose();
    _city.dispose();
    super.dispose();
  }

  String? _nullable(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    final repository = widget.repository ?? AccountStateRepository();
    final current = await repository.load();
    if (!mounted) return;
    final currentFailure = current.getLeft().toNullable();
    if (currentFailure != null) {
      setState(() {
        _loading = false;
        _error = currentFailure.message;
      });
      return;
    }
    final currentFlags = current.getRight().toNullable()!;
    if (currentFlags.isNewlyRegistered) {
      context.go(AppRoutes.changePassword);
      return;
    }
    if (currentFlags.profileComplete) {
      context.go(AppRoutes.home);
      return;
    }
    final result = await repository.completeProfile(
      address: _nullable(_address.text),
      country: _nullable(_country.text),
      city: _nullable(_city.text),
    );
    if (!mounted) return;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      setState(() {
        _loading = false;
        _error = failure.message;
      });
      return;
    }
    final flags = result.getRight().toNullable()!;
    if (!flags.profileComplete || flags.isNewlyRegistered) {
      setState(() {
        _loading = false;
        _error = 'dental.profileIncomplete'.tr();
      });
      return;
    }
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Scaffold(
          appBar: AppBar(title: Text('dental.profileCompletion'.tr())),
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.all(AppSpacing.pagePadding),
              children: [
                if (_error != null)
                  Text(_error!, style: TextStyle(color: context.colors.error)),
                AppTextField(
                  controller: _address,
                  label: 'profile.address'.tr(),
                  enabled: !_loading,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _country,
                  label: 'profile.country'.tr(),
                  enabled: !_loading,
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _city,
                  label: 'profile.city'.tr(),
                  enabled: !_loading,
                  textInputAction: TextInputAction.done,
                ),
                SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'dental.saveProfile'.tr(),
                  isLoading: _loading,
                  onPressed: _loading ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      );
}
