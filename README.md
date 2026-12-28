# CKA 2026: Zero to Certified

![CKA 2026](https://img.shields.io/badge/CKA-2026-yellow?style=for-the-badge&logo=kubernetes&logoColor=white) ![Kubernetes v1.37](https://img.shields.io/badge/Kubernetes-v1.37-326ce5?style=for-the-badge)

Free, hands-on prep for the **Certified Kubernetes Administrator (CKA)** exam as it runs in **2026**, from the YouTube channel **[Berlin Tech Diaries](https://www.youtube.com/@berlintechdiaries)**.

A 60-day course for complete beginners: we start with Docker, then add one Kubernetes component at a time. Every day has its own folder with the commands, YAML and a small task. Later days add **fix-it tasks** (a broken cluster for you to repair), because troubleshooting is 30% of the exam.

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

## Days

New days every **Tuesday, Wednesday, Friday and Saturday** (from 6 Jan 2027).

| Day | Topic | Video | Folder |
|---|---|---|---|
| 0 | Course intro: the exam in 2026 and the 60-day plan | [Watch](https://youtu.be/WLahG028I0Q) | [Day-00](Day-00-Course-Intro/) |
| 1 | Containers vs virtual machines, your first container | [Watch](https://youtu.be/Ua5Bpw01Q9o) | [Day-01](Day-01-Containers-vs-VMs/) |
| 2 | Docker images and your first Dockerfile | [Watch](https://youtu.be/aYH7ByJRq44) | [Day-02](Day-02-Images-and-First-Dockerfile/) |
| 3 | Dockerfile deep dive (CMD vs ENTRYPOINT, layer order) | [Watch](https://youtu.be/6yxA7mX3JGU) (Wed 23 Dec) | [Day-03](Day-03-Dockerfile-Deep-Dive/) |
| 4 | Multi-stage builds, distroless and .dockerignore | [Watch](https://youtu.be/E3slMaWll3U) (Sat 26 Dec) | [Day-04](Day-04-Multi-Stage-Builds/) |
| 5 | Docker volumes and networks | [Watch](https://youtu.be/vpI07vNKJmM) (Wed 30 Dec) | [Day-05](Day-05-Volumes-and-Networks/) |
| 6 | From Docker to containerd (OCI, CRI, crictl) | [Watch](https://youtu.be/kCmDZn5QlkE) (Sat 2 Jan) | [Day-06](Day-06-Docker-to-containerd/) |
| 7 | Why Kubernetes: 4 problems and desired state | [Watch](https://youtu.be/fqweVdO3FQ0) (Wed 6 Jan) | [Day-07](Day-07-Why-Kubernetes/) |
| 8 | Kubernetes architecture, one part at a time | [Watch](https://youtu.be/qRTeEGsgiac) (Fri 8 Jan) | [Day-08](Day-08-Kubernetes-Architecture/) |
| 9 | What happens when you create a Deployment | [Watch](https://youtu.be/1_VfG82CtIg) (Sat 9 Jan) | [Day-09](Day-09-What-Happens-On-Create/) |
| 10 | Your lab: a 3-node cluster with kind, kubeconfig and contexts | [Watch](https://youtu.be/XZyvloavx3o) (Tue 12 Jan) | [Day-10](Day-10-Your-Lab-kind-and-kubectl/) |
| 11 | YAML for Kubernetes: the 4 fields, dry-run and explain | [Watch](https://youtu.be/086cdqxa3Ms) (Wed 13 Jan) | [Day-11](Day-11-YAML-for-Kubernetes/) |
| 12 | Pods in depth: CrashLoopBackOff, ImagePullBackOff, Pending | [Watch](https://youtu.be/z6cyQCBbjhM) (Fri 15 Jan) | [Day-12](Day-12-Pods-in-Depth/) |
| 13 | ReplicaSets and Deployments: scaling, rolling updates, rollback | [Watch](https://youtu.be/CT3po0yatcQ) (Sat 16 Jan) | [Day-13](Day-13-ReplicaSets-and-Deployments/) |

Plan: Days 1-6 Docker → 7-11 Kubernetes basics → 12-26 running and scheduling apps → 27-29 storage → 30-38 security → 39-49 extending + networking (Gateway API) → 50-60 cluster lifecycle, troubleshooting, mock exam.

## How to use this repo

```bash
git clone https://github.com/Lokesh-ag/CKA-2026-Course.git
cd CKA-2026-Course/Day-01-Containers-vs-VMs
```

Day 1 shows how to install Docker. `kubectl` and [kind](https://kind.sigs.k8s.io/) come on Day 10. Later days also build a real cluster with kubeadm.

## Stay connected

- ▶️ YouTube: [Berlin Tech Diaries](https://www.youtube.com/@berlintechdiaries)
- ⭐ Star this repo if it helps, so others find it too.
- 💬 Questions or a topic you want covered? Open an issue or comment on the video.

Not affiliated with the Linux Foundation or the CNCF. Content licensed under [CC BY 4.0](LICENSE).
