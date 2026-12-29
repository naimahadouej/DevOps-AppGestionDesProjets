# Atelier 7 : Architecture Kubernetes (Minikube)

Appliqué à **AppGestionDesProjets** : gestion des entreprises, de leurs équipes, des projets et de leurs détails.

## Lancer
```bash
bash atelier7.sh
```

## Architecture observée
Minikube = un seul nœud (conteneur Docker) qui est à la fois Control Plane et Worker.

| Composant | Rôle pour notre application |
|---|---|
| kube-apiserver | reçoit la demande de création de `gestion-projets-pod` |
| etcd | enregistre la définition du Pod (pas les données métier, qui sont dans MySQL) |
| kube-scheduler | affecte le Pod au nœud `minikube` |
| kube-controller-manager | fait tourner les contrôleurs qui surveillent l'état du cluster |
| kubelet | demande au runtime de lancer les conteneurs `mysql` et `backend` |
| kube-proxy | gère les règles réseau des Services |
| CoreDNS | DNS interne du cluster |

Le backend peut redémarrer une ou deux fois le temps que MySQL soit prêt : c'est normal.
Ce Pod de test n'est pas exposé et ses données sont perdues à sa suppression.

## Quelle solution selon le contexte ?
- **Formation** : Minikube, simple et local.
- **Test** : Minikube ou un cluster léger et jetable.
- **Quasi-production** : kubeadm, avec plusieurs nœuds séparés.
