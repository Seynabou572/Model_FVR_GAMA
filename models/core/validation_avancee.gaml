/**
 * VALIDATION AVANCEE — complète core/validation.gaml avec les volets qui
 * n'y étaient pas encore : Nash-Sutcliffe sur le niveau d'eau simulé,
 * comparaison du R0 simulé à une fourchette de référence, confrontation
 * SEIR / séroprévalence de terrain, et découpage calibration/validation
 * (out-of-sample).
 *
 * IMPORTANT : toutes les valeurs de référence ci-dessous sont des
 * PLACEHOLDERS (0.0 ou chemins fictifs). Ce sont des paramètres
 * scientifiques qui doivent venir de vos propres sources (relevés de
 * terrain, littérature) — je ne les invente pas. Tant qu'elles restent à
 * 0.0 / non renseignées, les actions le signalent explicitement au lieu de
 * valider silencieusement quoi que ce soit.
 */
model ValidationAvancee

import "parametres_globaux.gaml"
import "climat.gaml"
import "../environnement/mare.gaml"
import "../agents/vecteur.gaml"
import "../agents/humain.gaml"
import "../agents/animal.gaml"

global {

    // =========================================================================
    // 1. NASH-SUTCLIFFE — niveau d'eau simulé vs relevés de terrain
    // =========================================================================
    // NSE = 1 - sum((obs_i - sim_i)^2) / sum((obs_i - mean(obs))^2)
    // NSE = 1 : ajustement parfait ; NSE = 0 : équivalent à la moyenne des
    // observations ; NSE < 0 : plus mauvais que la moyenne. Soti et al. 2010
    // valident leur modèle hydrique à NSE > 0.7 sur 4 des mares de Barkedji.

    // TODO : remplacer par le chemin réel de vos relevés de terrain (CSV à
    // deux colonnes : jour, niveau_observe — même convention que CLIMAT_CSV).
    string NIVEAU_OBSERVE_CSV <- "../includes/niveau_observe.csv";
    float  seuil_nse_acceptable <- 0.7;

    action calculer_nash_sutcliffe(mare cible) {
        if (cible = nil) {
            write "NASH-SUTCLIFFE : aucune mare cible fournie.";
            return;
        }

        matrix donnees_obs;
        try {
            donnees_obs <- matrix(file(NIVEAU_OBSERVE_CSV));
        } catch {
            write "NASH-SUTCLIFFE : fichier d'observation introuvable (" + NIVEAU_OBSERVE_CSV + ").";
            write "  -> renseignez NIVEAU_OBSERVE_CSV avec vos relevés de terrain avant d'appeler cette action.";
            return;
        }

        int n <- min(donnees_obs.rows, length(cible.historique_surface));
        if (n <= 1) {
            write "NASH-SUTCLIFFE : série trop courte pour être évaluée (n=" + n + ").";
            return;
        }

        list<float> obs <- [];
        list<float> sim <- [];
        loop i from: 0 to: n - 1 {
            try {
                add float(donnees_obs[1, i]) to: obs;
                add cible.historique_surface[i] to: sim;
            } catch { }
        }
        if (empty(obs)) {
            write "NASH-SUTCLIFFE : aucune valeur exploitable dans le fichier d'observation.";
            return;
        }

        float moyenne_obs <- mean(obs);
        float somme_carres_residus <- 0.0;
        float somme_carres_ecarts  <- 0.0;
        loop i from: 0 to: length(obs) - 1 {
            somme_carres_residus <- somme_carres_residus + (obs[i] - sim[i]) ^ 2;
            somme_carres_ecarts  <- somme_carres_ecarts  + (obs[i] - moyenne_obs) ^ 2;
        }
        float nse <- (somme_carres_ecarts > 0.0)
            ? (1.0 - somme_carres_residus / somme_carres_ecarts)
            : #max_float;

        write "=========================================================";
        write "NASH-SUTCLIFFE — mare " + cible;
        write "  n observations : " + length(obs);
        write "  NSE = " + with_precision(nse, 3)
            + (nse >= seuil_nse_acceptable
                ? "  (>= seuil " + seuil_nse_acceptable + " : conforme Soti et al. 2010)"
                : "  (< seuil " + seuil_nse_acceptable + " : à recalibrer)");
        write "=========================================================";
    }

    // =========================================================================
    // 2. R0 SIMULE vs FOURCHETTE DE REFERENCE PUBLIEE
    // =========================================================================
    // TODO : remplacer ces deux bornes par les valeurs qui font autorité pour
    // votre étude (littérature Ae. vexans / Cx. poicilipes pour la FVR au
    // Ferlo). Laissées à 0.0 par défaut pour qu'aucune comparaison ne soit
    // faite avec des bornes inventées.
    float R0_local_min_ref <- 0.0;
    float R0_local_max_ref <- 0.0;

    action comparer_R0_reference {
        list<mare> mares_actives <- mare where (each.loc_jours > 0);
        if (empty(mares_actives)) {
            write "COMPARAISON R0 : aucune mare active (loc_jours > 0) à évaluer.";
            return;
        }

        list<float> R0s   <- mares_actives collect each.R0_local;
        float       r0_moy <- mean(R0s);
        float       r0_min <- min(R0s);
        float       r0_max <- max(R0s);
        bool        bornes_definies <- (R0_local_max_ref > 0.0);

        write "=========================================================";
        write "COMPARAISON R0 LOCAL A LA REFERENCE";
        write "  mares évaluées                  : " + length(mares_actives);
        write "  R0 moyen                        : " + with_precision(r0_moy, 3);
        write "  R0 min / max                    : " + with_precision(r0_min, 3) + " / " + with_precision(r0_max, 3);
        if (bornes_definies) {
            bool conforme <- (r0_moy >= R0_local_min_ref and r0_moy <= R0_local_max_ref);
            write "  fourchette de référence         : [" + R0_local_min_ref + ", " + R0_local_max_ref + "]";
            write "  " + (conforme ? ">>> dans la fourchette attendue" : ">>> HORS fourchette attendue");
        } else {
            write "  >>> aucune fourchette de référence renseignée (R0_local_max_ref = 0) : non évaluable.";
        }
        write "=========================================================";
    }

    // =========================================================================
    // 3. SEIR SIMULE vs SEROPREVALENCE DE TERRAIN
    // =========================================================================
    // TODO : remplacer par la séroprévalence publiée pour votre zone/période
    // (p.ex. Chevalier et al. pour Barkedji), exprimée en fraction (0-1).
    float seroprevalence_humaine_ref <- 0.0;
    float seroprevalence_animale_ref <- 0.0;
    float tolerance_seroprevalence   <- 0.10;  // +/- 10 points de pourcentage

    action comparer_seroprevalence {
        list<humain> H <- humain;
        list<animal> A <- animal;
        float seroprev_h_sim <- empty(H) ? 0.0
            : float(length(H where (each.etat_sante = "R" or each.etat_sante = "I"))) / length(H);
        float seroprev_a_sim <- empty(A) ? 0.0
            : float(length(A where (each.etat_sante = "R" or each.etat_sante = "I"))) / length(A);

        write "=========================================================";
        write "SEIR SIMULE vs SEROPREVALENCE DE TERRAIN";
        write "  humains : simulé " + with_precision(seroprev_h_sim * 100, 1) + "%  |  référence "
            + (seroprevalence_humaine_ref > 0.0
                ? (string(with_precision(seroprevalence_humaine_ref * 100, 1)) + "%")
                : "non renseignée");
        write "  animaux : simulé " + with_precision(seroprev_a_sim * 100, 1) + "%  |  référence "
            + (seroprevalence_animale_ref > 0.0
                ? (string(with_precision(seroprevalence_animale_ref * 100, 1)) + "%")
                : "non renseignée");

        if (seroprevalence_humaine_ref > 0.0) {
            bool ok_h <- abs(seroprev_h_sim - seroprevalence_humaine_ref) <= tolerance_seroprevalence;
            write "  >>> humains " + (ok_h ? "dans la tolérance" : "HORS tolérance")
                + " (+/- " + int(tolerance_seroprevalence * 100) + " pts)";
        }
        if (seroprevalence_animale_ref > 0.0) {
            bool ok_a <- abs(seroprev_a_sim - seroprevalence_animale_ref) <= tolerance_seroprevalence;
            write "  >>> animaux " + (ok_a ? "dans la tolérance" : "HORS tolérance")
                + " (+/- " + int(tolerance_seroprevalence * 100) + " pts)";
        }
        write "=========================================================";
    }

    // =========================================================================
    // 4. VALIDATION OUT-OF-SAMPLE (calibration / validation)
    // =========================================================================
    // Découpe la fenêtre climatique chargée en deux parts : la première sert
    // à la calibration, la seconde à la validation. Le critère de
    // co-abondance (validation.gaml) doit être recalculé séparément sur
    // chaque part pour vérifier qu'il tient hors de l'échantillon de
    // calibrage.
    int jour_coupure_calibration <- jour_debut_simulation
        + int((jour_fin_simulation - jour_debut_simulation) * 0.7);

    action diagnostiquer_out_of_sample {
        write "=========================================================";
        write "VALIDATION OUT-OF-SAMPLE";
        write "  période de calibration : jour " + jour_debut_simulation + " à " + jour_coupure_calibration;
        write "  période de validation  : jour " + jour_coupure_calibration + " à " + jour_fin_simulation;
        write "  -> lancez deux exécutions distinctes (jour_fin_simulation =";
        write "     jour_coupure_calibration pour la calibration, puis";
        write "     jour_debut_simulation = jour_coupure_calibration pour la";
        write "     validation) et comparez les deux indices de co-abondance";
        write "     obtenus via calculer_co_abondance().";
        write "=========================================================";
    }
}
