# CKA 2026: Zero to Certified

![CKA 2026](https://img.shields.io/badge/CKA-2026-yellow?style=for-the-badge&logo=kubernetes&logoColor=white) ![Kubernetes v1.37](https://img.shields.io/badge/Kubernetes-v1.37-326ce5?style=for-the-badge)

Free, hands-on prep for the **Certified Kubernetes Administrator (CKA)** exam as it runs in **2026**, from the YouTube channel **[Berlin Tech Diaries](https://www.youtube.com/@berlintechdiaries)**.

Every episode has its own folder with the commands, YAML and a **fix-it task** (a broken cluster for you to repair), because troubleshooting is 30% of the exam.

▶️ **Playlist:** CKA 2026: Zero to Certified on [Berlin Tech Diaries](https://www.youtube.com/@berlintechdiaries/playlists)

## The 2026 exam at a glance

| | |
|---|---|
| Kubernetes version | v1.37 |
| Format | Hands-on, real clusters, no multiple choice |
| Duration | 2 hours |
| Pass mark | 66% |
| Price | $445, incl. 1 free retake and 2 killer.sh sessions |
| Valid for | 2 years |

| Domain | Weight |
|---|---|
| Troubleshooting | 30% |
| Cluster Architecture, Installation & Configuration | 25% |
| Services & Networking | 20% |
| Workloads & Scheduling | 15% |
| Storage | 10% |

Source: [Linux Foundation CKA page](https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/), checked December 2026. Always check it before booking; details change.

**New since the old exam:** Helm, Kustomize, Gateway API, CRDs and operators, extension interfaces (CNI, CSI, CRI), HA control plane, workload autoscaling. The community Ingress NGINX controller was [retired in March 2026](https://kubernetes.io/blog/2025/11/11/ingress-nginx-retirement/), so this course teaches the Gateway API properly.

## Episodes

| # | Episode | Video | Folder |
|---|---|---|---|
| 1 | What changed in 2026, exam format, study plan, practice cluster | [Watch](https://youtu.be/rfIkJ5xv-gM) | [Ep01](Ep01-What-Changed-and-Lab-Setup/) |
| 2 | What happens when you run `kubectl apply` (architecture) | coming soon | |
| 3 | Pods, YAML and kubectl speed | coming soon | |

Planned modules: Workloads & Scheduling → Services & Networking (incl. Gateway API) → Storage → Cluster Architecture (RBAC, kubeadm, upgrades, Helm, operators) → Troubleshooting → full timed mock exam.

## How to use this repo

```bash
git clone https://github.com/Lokesh-ag/CKA-2026-Course.git
cd CKA-2026-Course/Ep01-What-Changed-and-Lab-Setup
```

You need Docker (or Podman), `kubectl` and [kind](https://kind.sigs.k8s.io/) for the practice cluster. Later episodes also build a real cluster with kubeadm.

## Stay connected

- ▶️ YouTube: [Berlin Tech Diaries](https://www.youtube.com/@berlintechdiaries)
- ⭐ Star this repo if it helps, so others find it too.
- 💬 Questions or a topic you want covered? Open an issue or comment on the video.

Not affiliated with the Linux Foundation or the CNCF. Content licensed under [CC BY 4.0](LICENSE).
