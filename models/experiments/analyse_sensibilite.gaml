/**
 * Criblage Morris des 17 paramètres mécanistes qui peuvent modifier
 * les infections animales cumulées. Le climat, la géographie et le
 * cas index restent fixes.
 */
model AnalyseSensibilite

import "../core/initialisation.gaml"

// Contrôle de stochasticité : dix répétitions indépendantes.
experiment StochasticiteBaselineAnimal type: batch repeat: 10 keep_seed: false parallel: 1
    until: cycle >= duree_simulation {
    parameter "Base spatiale Zone 3" var: base_zone3 <- true;
    parameter "Début (jour de l'année)" var: jour_debut_simulation <- 182;
    parameter "Fin (jour de l'année)" var: jour_fin_simulation <- 273;
    parameter "Durée" var: duree_simulation <- 92;
    parameter "Expérience" var: type_experience <- "Animal";
    parameter "Mode sensibilité" var: mode_sensibilite <- true;
    parameter "Export détaillé" var: export_detail <- false;

    init {
        save ["repetition", "nb_infections_animales_cumulees"]
            to: "../../outputs/stochastique_fvr_animaux_brut.csv"
            format: "csv" rewrite: true;
    }

    reflex enregistrer_repetitions {
        int repetition <- 0;
        ask simulations {
            repetition <- repetition + 1;
            save [repetition, nb_infections_animales_cumulees]
                to: "../../outputs/stochastique_fvr_animaux_brut.csv"
                format: "csv" rewrite: false;
        }
    }
}

experiment SensibiliteMorrisAnimal type: batch repeat: 1 keep_seed: true
    until: cycle >= duree_simulation {
    parameter "Base spatiale Zone 3" var: base_zone3 <- true;
    parameter "Début (jour de l'année)" var: jour_debut_simulation <- 182;
    parameter "Fin (jour de l'année)" var: jour_fin_simulation <- 273;
    parameter "Durée" var: duree_simulation <- 92;
    parameter "Expérience" var: type_experience <- "Animal";
    parameter "Mode sensibilité" var: mode_sensibilite <- true;
    parameter "Export détaillé" var: export_detail <- false;

    parameter "Gmax (mm/j)" var: Gmax_defaut min: 10.0 max: 20.0;
    parameter "k_sol" var: k_sol_defaut min: 0.0 max: 1.0;
    parameter "Pertes L (mm/j)" var: L_perte_defaut min: 5.0 max: 20.0;
    parameter "Ruissellement Kr" var: Kr_defaut min: 0.15 max: 0.40;
    parameter "Forme alpha" var: alpha_forme_defaut min: 1.0 max: 3.0;
    parameter "Bassin versant lit (n)" var: n_bassin_lit min: 1.0 max: 20.0;
    parameter "Bassin versant hors lit (n)" var: n_bassin_hors_lit min: 1.0 max: 20.0;

    parameter "Fécondité Aedes lambda" var: lambda_aedes min: 50.0 max: 800.0;
    parameter "Capacité larvaire Culex (ind/m²)" var: Emax_culex min: 10.0 max: 7000.0;
    parameter "Transmission Aedes vers hôte b" var: b_aedes min: 0.133 max: 0.333;
    parameter "Transmission hôte vers Aedes c" var: c_aedes min: 0.30 max: 0.85;
    parameter "Transmission hôte vers Culex c" var: c_culex min: 0.083 max: 0.467;
    parameter "Zoophilie" var: preference_zoophilie min: 0.95 max: 1.0;
    parameter "Distance d'abreuvement max (m)" var: distance_abreuvement_max min: 3000.0 max: 9000.0;
    parameter "Incubation hôte (j)" var: duree_incubation min: 1.0 max: 3.0;
    parameter "Infectiosité hôte (j)" var: duree_infection min: 3.0 max: 5.0;
    parameter "EIP en degrés-jours" var: degres_jours_eip min: 117.6 max: 176.4;

    method morris outputs: ["nb_infections_animales_cumulees"]
        sample: 10 levels: 4
        report: "../../outputs/morris_fvr_animaux.csv"
        results: "../../outputs/morris_fvr_animaux_brut.csv";
}

experiment ScenariosSensibiliteAnimal type: batch repeat: 10 keep_seed: true
    until: cycle >= duree_simulation {
    int scenarios_enregistres <- 0;

    parameter "Base spatiale Zone 3" var: base_zone3 <- true;
    parameter "Début (jour de l'année)" var: jour_debut_simulation <- 182;
    parameter "Fin (jour de l'année)" var: jour_fin_simulation <- 273;
    parameter "Durée" var: duree_simulation <- 92;
    parameter "Expérience" var: type_experience <- "Animal";
    parameter "Mode sensibilité" var: mode_sensibilite <- true;
    parameter "Export détaillé" var: export_detail <- false;

    parameter "Gmax (mm/j)" var: Gmax_defaut min: 10.0 max: 20.0;
    parameter "k_sol" var: k_sol_defaut min: 0.0 max: 1.0;
    parameter "Pertes L (mm/j)" var: L_perte_defaut min: 5.0 max: 20.0;
    parameter "Ruissellement Kr" var: Kr_defaut min: 0.15 max: 0.40;
    parameter "Forme alpha" var: alpha_forme_defaut min: 1.0 max: 3.0;
    parameter "Bassin versant lit (n)" var: n_bassin_lit min: 1.0 max: 20.0;
    parameter "Bassin versant hors lit (n)" var: n_bassin_hors_lit min: 1.0 max: 20.0;
    parameter "Fécondité Aedes lambda" var: lambda_aedes min: 50.0 max: 800.0;
    parameter "Capacité larvaire Culex (ind/m²)" var: Emax_culex min: 10.0 max: 7000.0;
    parameter "Transmission Aedes vers hôte b" var: b_aedes min: 0.133 max: 0.333;
    parameter "Transmission hôte vers Aedes c" var: c_aedes min: 0.30 max: 0.85;
    parameter "Transmission hôte vers Culex c" var: c_culex min: 0.083 max: 0.467;
    parameter "Zoophilie" var: preference_zoophilie min: 0.95 max: 1.0;
    parameter "Distance d'abreuvement max (m)" var: distance_abreuvement_max min: 3000.0 max: 9000.0;
    parameter "Incubation hôte (j)" var: duree_incubation min: 1.0 max: 3.0;
    parameter "Infectiosité hôte (j)" var: duree_infection min: 3.0 max: 5.0;
    parameter "EIP en degrés-jours" var: degres_jours_eip min: 117.6 max: 176.4;
    parameter "Identifiant du scénario" var: sensibilite_scenario_id;

    method exploration from: "../../outputs/scenarios_fvr_animaux_design.csv";

    reflex enregistrer_scenario when: cycle >= duree_simulation - 1 {
        if (scenarios_enregistres = 0) {
            save ["scenario_id", "Gmax", "k_sol", "L_perte", "Kr", "alpha",
                  "n_bassin_lit", "n_bassin_hors_lit", "lambda_aedes", "Emax_culex",
                  "b_aedes", "c_aedes", "c_culex", "preference_zoophilie",
                  "distance_abreuvement_max", "duree_incubation", "duree_infection",
                  "degres_jours_eip", "infections_animales_moyenne",
                  "infections_animales_min", "infections_animales_max"]
                to: "../../outputs/scenarios_fvr_animaux_resultats.csv"
                format: "csv" rewrite: true;
        }
        save [sensibilite_scenario_id, Gmax_defaut, k_sol_defaut, L_perte_defaut,
              Kr_defaut, alpha_forme_defaut, n_bassin_lit, n_bassin_hors_lit,
              lambda_aedes, Emax_culex, b_aedes, c_aedes, c_culex,
              preference_zoophilie, distance_abreuvement_max, duree_incubation,
              duree_infection, degres_jours_eip,
              simulations mean_of (each.nb_infections_animales_cumulees),
              simulations min_of (each.nb_infections_animales_cumulees),
              simulations max_of (each.nb_infections_animales_cumulees)]
            to: "../../outputs/scenarios_fvr_animaux_resultats.csv"
            format: "csv" rewrite: false;
        scenarios_enregistres <- scenarios_enregistres + 1;
    }
}
