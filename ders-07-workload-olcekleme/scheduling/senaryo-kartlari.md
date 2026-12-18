# Atölye: Scheduling Bulmacası

Her kart için doğru kuralı seçin: `nodeSelector`, `nodeAffinity` (required / preferred), `podAntiAffinity`,
`taint + toleration`, `topologySpreadConstraints`, `DaemonSet`. Gerekçenizi bir cümleyle yazın.

| # | Senaryo | Kural | Gerekçe |
|---|---|---|---|
| 1 | ML eğitim işi sadece GPU'lu node'larda çalışmalı, başka hiçbir iş GPU node'una gitmemeli. | | |
| 2 | Log toplayıcı her node'da tam bir kopya çalışmalı. | | |
| 3 | API'nin 3 kopyası aynı node'a düşmemeli; bir node giderse servis ayakta kalmalı. | | |
| 4 | Veritabanı mümkünse SSD'li node'a gitsin, yoksa yine de çalışsın. | | |
| 5 | Prod node'larına sadece prod iş yükleri yerleşebilsin. | | |
| 6 | Ödeme servisi ile önbelleği aynı availability zone'da olsun (gecikme). | | |
| 7 | Bir node bakıma alınacak; üzerindeki pod'lar kontrollü taşınmalı ve en az 2 API pod'u ayakta kalmalı. | | |

## Cevap anahtarı (eğitmen)
1. GPU node'una taint + iş yüküne toleration **ve** nodeSelector/affinity (ikisi birlikte: taint dışarıda tutar, selector içeri çeker)
2. DaemonSet
3. podAntiAffinity (required) ya da topologySpreadConstraints
4. nodeAffinity preferred
5. Taint + toleration
6. podAffinity, topologyKey: topology.kubernetes.io/zone
7. `kubectl drain` + PodDisruptionBudget (minAvailable: 2)
