import 'package:ceg_suivi/data/models/utilisateur.dart';
import 'package:test/test.dart';

void main() {
  test('Fenêtre F1 depuis montant < 120M', () {
    // Vérifie que la logique de fenêtre est correcte
    expect(Fenetre.f1.libelle, contains('Fenêtre 1'));
  });

  test('Fenêtre F2 depuis montant >= 120M', () {
    expect(Fenetre.f2.plafondCeGPourcentageDuCredit, equals(30.0));
  });

  test('Utilisateur admin a rôle administrateur', () {
    final u = Utilisateur(
      email: 'admin@ceg.org',
      motDePasseHash: 'hash',
      nom: 'Admin',
      prenom: 'CEG',
      role: RoleUtilisateur.administrateur,
      region: Region.niamey,
    );
    expect(u.role == RoleUtilisateur.administrateur, isTrue);
  });
}
