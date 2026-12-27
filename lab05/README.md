# ЛР № 5: Розгортання застосунку в кластері Kubernetes

Варіант № 2 - «Каталог книг бібліотеки» (`sadkovyi-02-app:1.0.0`, простір імен `lab5-sadkovyi`).
Автор: Садковий Єгор, група 491.

## Послідовність команд відтворення кластера

1. Створити локальний тривузловий кластер `kind`:
```powershell
kind create cluster --config kind-cluster.yaml
kubectl get nodes
```

2. Зібрати образ застосунку з `../lab01` і завантажити його на вузли кластера:
```powershell
docker build -t sadkovyi-02-app:1.0.0 ..\lab01
kind load docker-image sadkovyi-02-app:1.0.0 --name cloud-lab
```

3. Створити простір імен, секрет (імперативно, без додавання у Git) та застосувати маніфести:
```powershell
kubectl apply -f namespace.yaml
kubectl create secret generic app-secret -n lab5-sadkovyi --from-literal=DB_USER=appuser --from-literal=DB_PASSWORD="<your-password>"
kubectl apply -f configmap.yaml
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
kubectl rollout status deployment/app -n lab5-sadkovyi
```

4. Перевірити доступ через тунель `port-forward`:
```powershell
kubectl port-forward -n lab5-sadkovyi svc/app 8080:80
```
Після цього застосунок доступний на `http://localhost:8080/health`, `http://localhost:8080/` і `http://localhost:8080/books`.

5. Видалення кластера після завершення роботи:
```powershell
kind delete cluster --name cloud-lab
```
