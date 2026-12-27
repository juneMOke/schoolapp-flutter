import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/geo/address_geo_catalog.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_email_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_password_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_phone_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/my_schools/domain/new_school.dart';
import 'package:school_app_flutter/features/my_schools/presentation/cubit/my_schools_cubit.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/open_school.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// « Nouvelle école » (équipe ETEELO) : crée l'école et sa direction, puis y
/// entre sur l'assistant de configuration.
class NewSchoolButton extends StatelessWidget {
  const NewSchoolButton({super.key});

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: () async {
      final cubit = context.read<MySchoolsCubit>();
      final id = await showKubaPopin<String>(
        context,
        BlocProvider.value(value: cubit, child: const NewSchoolPopin()),
      );
      if (id == null || !context.mounted) return;
      await openSchool(context, id, landing: AppRoutesNames.configurationPath);
    },
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 48),
      shape: const StadiumBorder(),
      backgroundColor: AppColors.terreCuite,
      foregroundColor: AppColors.textOnDark,
      textStyle: AppTextStyles.action.copyWith(
        fontFamily: AppTextStyles.moneyTabular.fontFamily,
        letterSpacing: 0,
      ),
    ),
    icon: const Icon(Icons.add_rounded, size: 20),
    label: Text(AppLocalizations.of(context)!.msNewSchool),
  );
}

/// Rend l'identifiant de l'école créée, `null` si l'on renonce.
class NewSchoolPopin extends StatefulWidget {
  const NewSchoolPopin({super.key});

  @override
  State<NewSchoolPopin> createState() => _NewSchoolPopinState();
}

class _NewSchoolPopinState extends State<NewSchoolPopin> {
  /// L'application est déployée à Kinshasa : ni pays ni ville à choisir, mais
  /// le serveur les exige.
  static const _country = 'RDC';
  static const _city = AddressGeoCatalog.defaultCity;
  static const int _minPassword = 8;

  final _name = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _lastName = TextEditingController();
  final _firstName = TextEditingController();
  final _headEmail = TextEditingController();
  final _password = TextEditingController();
  late final _all = [
    _name,
    _address,
    _phone,
    _email,
    _lastName,
    _firstName,
    _headEmail,
    _password,
  ];

  AddressGeoCatalog? _geo;
  String? _district;
  String? _municipality;
  bool _busy = false;
  Failure? _failure;

  @override
  void initState() {
    super.initState();
    AddressGeoCatalog.load().then((geo) {
      if (mounted) setState(() => _geo = geo);
    });
  }

  @override
  void dispose() {
    for (final controller in _all) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _ready =>
      !_busy &&
      _district != null &&
      _municipality != null &&
      _all.every((c) => c.text.trim().isNotEmpty) &&
      _email.text.contains('@') &&
      _headEmail.text.contains('@') &&
      _password.text.length >= _minPassword;

  bool get _dirty =>
      _district != null || _all.any((c) => c.text.trim().isNotEmpty);

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final result = await context.read<MySchoolsCubit>().createSchool(
      NewSchool(
        name: _name.text.trim(),
        country: _country,
        city: _city,
        district: _district!,
        municipality: _municipality!,
        address: _address.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        headFirstName: _firstName.text.trim(),
        headLastName: _lastName.text.trim(),
        headEmail: _headEmail.text.trim(),
        headPassword: _password.text,
      ),
    );
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _busy = false;
        _failure = failure;
      }),
      (id) => Navigator.of(context).pop(id),
    );
  }

  static String _failureText(Failure failure, AppLocalizations l10n) =>
      switch (failure) {
        NetworkFailure() => l10n.msNewSchoolUnsure,
        UnauthorizedFailure() => l10n.msNewSchoolForbidden,
        _ => l10n.msNewSchoolRefused,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: Listenable.merge(_all),
      builder: (context, _) {
        final submit = _ready ? _create : null;
        return KubaPopin(
          overtitle: l10n.msTeam,
          title: l10n.msNewSchool,
          locked: _busy,
          unsaved: _dirty,
          onSubmit: submit,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.md,
            children: [
              Text(l10n.msNewSchoolLead, style: AppTextStyles.body),
              KubaPopinCard(child: _school(l10n)),
              KubaPopinCard(child: _head(l10n)),
              if (_failure case final failure?)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _failureText(failure, l10n),
                    style: AppTextStyles.body.copyWith(color: AppColors.error),
                  ),
                ),
            ],
          ),
          actions: [
            KubaButton(
              tone: KubaButtonTone.outline,
              label: l10n.cancel,
              onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
            ),
            KubaButton(
              label: l10n.msNewSchoolCreate,
              icon: Icons.add_rounded,
              busy: _busy,
              onPressed: submit,
            ),
          ],
        );
      },
    );
  }

  Widget _school(AppLocalizations l10n) {
    final district = _district;
    return _Fields([
      EteeloTextInput(
        controller: _name,
        label: l10n.configurationSchoolName,
        required: true,
        autofocus: true,
        enabled: !_busy,
      ),
      EteeloSelectInput<String>(
        label: l10n.configurationSchoolDistrict,
        required: true,
        enabled: !_busy,
        value: district,
        items: [
          for (final d in _geo?.districtsForCity(_city) ?? const <String>[])
            EteeloSelectItem(value: d, label: d),
        ],
        // Une commune d'un autre district ferait une adresse fausse.
        onChanged: (value) => setState(() {
          _district = value;
          _municipality = null;
        }),
      ),
      EteeloSelectInput<String>(
        label: l10n.configurationSchoolMunicipality,
        required: true,
        enabled: !_busy && district != null,
        placeholder: district == null
            ? l10n.configurationSchoolMunicipalityPlaceholder
            : null,
        value: _municipality,
        items: [
          if (district != null)
            for (final m
                in _geo?.municipalitiesForDistrict(_city, district) ??
                    const <String>[])
              EteeloSelectItem(value: m, label: m),
        ],
        onChanged: (value) => setState(() => _municipality = value),
      ),
      EteeloTextInput(
        controller: _address,
        label: l10n.configurationSchoolAddress,
        required: true,
        enabled: !_busy,
      ),
      EteeloPhoneInput(
        controller: _phone,
        label: l10n.configurationSchoolPhone,
        required: true,
        enabled: !_busy,
      ),
      EteeloEmailInput(
        controller: _email,
        label: l10n.configurationSchoolEmail,
        enabled: !_busy,
      ),
    ]);
  }

  Widget _head(AppLocalizations l10n) => _Fields(title: l10n.msNewSchoolHead, [
    EteeloTextInput(
      controller: _lastName,
      label: l10n.msNewSchoolLastName,
      required: true,
      enabled: !_busy,
    ),
    EteeloTextInput(
      controller: _firstName,
      label: l10n.msNewSchoolFirstName,
      required: true,
      enabled: !_busy,
    ),
    EteeloEmailInput(
      controller: _headEmail,
      label: l10n.msNewSchoolEmail,
      enabled: !_busy,
    ),
    EteeloPasswordInput(
      controller: _password,
      label: l10n.msNewSchoolPassword,
      enabled: !_busy,
    ),
    Text(
      l10n.msNewSchoolPasswordHint,
      style: AppTextStyles.caption.copyWith(color: AppColors.textMutedAa),
    ),
  ]);
}

class _Fields extends StatelessWidget {
  final String? title;
  final List<Widget> children;

  const _Fields(this.children, {this.title});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.md,
    children: [
      if (title != null)
        Semantics(
          header: true,
          child: Text(
            title!,
            style: AppTextStyles.action.copyWith(color: AppColors.bleuProfond),
          ),
        ),
      ...children,
    ],
  );
}
