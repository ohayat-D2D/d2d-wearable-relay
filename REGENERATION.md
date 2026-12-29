# Regeneration sequence

Run from the repository root. Each script writes the `.mat` file
listed in README.md.

## 1. Core tables
    run_overall
    compute_energy_breakdown
    run_LOCO_stress
    run_cache_ablation

## 2. Sweeps
    sweep_deadline_all
    sweep_deadline_stress
    sweep_density
    sweep_weights
    sweep_tcache
    sweep_eeg_priority

## 3. Matched discovery
    run_cached_nearest
    run_cached_max_csi
    run_cached_energy
    run_cached_nearest_periodic
    run_periodic_dsel_baselines

## 4. Validation / new experiments
    run_topology_variability
    run_latency_percentiles
    run_published_baseline
    run_interference
    compute_ablation_ci
    compute_cache_ci

## 5. Figures
    plot_overall
    plot_priority
    plot_fairness
    plot_load_sweep_v2
    plot_deadline_sweep_v2
    plot_tcache_sweep_v2
    run_mobility; plot_mobility
    run_shadowing; plot_shadowing
    run_discovery; plot_discovery
