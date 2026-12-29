# D2D-Assisted Relay and Discovery for Wearable EEG/ECG Bio-signal Networks

Simulator, configuration, raw experimental data, and reproduction scripts for
IEEE Access manuscript Access-2026-64233.

## Requirements
MATLAB R2018a or later (Statistics and Machine Learning Toolbox for `tinv`).

## Table / figure -> generating script -> seeds

| Manuscript item | Script | Seeds |
|---|---|---|
| Table `overall_performance` | `run_overall.m` | 1:10 |
| Table `energy_breakdown` | `compute_energy_breakdown.m` | 1:10 |
| Table `ablation` | `run_LOCO_stress.m` + `run_cache_ablation.m` | 1:10 |
| Table `deadline_sweep` | `sweep_deadline_all.m` + `sweep_deadline_stress.m` | 1:10 |
| Table `density_sweep` | `sweep_density.m` | 1:10 |
| Table `weight_perturbation` | `sweep_weights.m` | 1:10 |
| Table `tcache_sweep` | `sweep_tcache.m` | 1:10 |
| Table `matched_discovery` | `run_cached_nearest.m`, `run_cached_max_csi.m`, `run_cached_energy.m`, `run_cached_nearest_periodic.m` | 1:10 |
| Table `eeg_priority_sensitivity` | `sweep_eeg_priority.m` | 1:5 |
| Table `topology_variability` | `run_topology_variability.m` | topo 1000:1009 |
| Table `ablation_ci` | `compute_ablation_ci.m`, `compute_cache_ci.m` | — |
| Table `latency_percentiles` | `run_latency_percentiles.m` | 1:10 |
| Table `published_baseline` | `run_published_baseline.m` | 1:10 |
| Table `interference` | `run_interference.m` | 1:10 |
| Fig 3, 7, 9 | `plot_overall.m`, `plot_priority.m`, `plot_fairness.m` | — |
| Fig 4, 5, 8 | `run_mobility.m`, `run_shadowing.m`, `run_discovery.m` + plot scripts | 1:10 |
| Fig 6, 12 | `plot_load_sweep_v2.m`, `plot_deadline_sweep_v2.m` | — |

## Data sources
- MIT-BIH Arrhythmia Database (PhysioNet): https://physionet.org/content/mitdb/
- PhysioNet EEGMMIDB: https://physionet.org/content/eegmmidb/
Datasets are not redistributed; download from PhysioNet.
