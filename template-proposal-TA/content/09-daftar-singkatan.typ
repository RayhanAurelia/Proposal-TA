// ============================================================
// OPSIONAL EDIT — Daftar singkatan, tambah/hapus baris sesuai kebutuhan
// ============================================================

#import "../template/lib.typ": headz

#headz[DAFTAR SINGKATAN]
#v(1cm)
#set text(size: 12pt)
#table(
  columns: (3cm, 1fr),
  stroke: none,
  inset: (x: 0pt, y: 0.6em),
  [*Singkatan*], [*Kepanjangan*],
  [API], [_Application Programming Interface_],
  [CC BY], [_Creative Commons Attribution_],
  [CPU], [_Central Processing Unit_],
  [DCG], [_Discounted Cumulative Gain_],
  [DREAM], [_Dynamic Recurrent Basket Model_],
  [FPMC], [_Factorizing Personalized Markov Chains_],
  [IDCG], [_Ideal Discounted Cumulative Gain_],
  [ITS], [Institut Teknologi Sepuluh Nopember],
  [JSON], [_JavaScript Object Notation_],
  [kNN], [_k-Nearest Neighbors_],
  [LLM], [_Large Language Model_],
  [NBR], [_Next Basket Recommendation_],
  [NDCG], [_Normalized Discounted Cumulative Gain_],
  [PIF], [_Personalized Item Frequency_],
  [RNN], [_Recurrent Neural Network_],
  [TAIW], [_Time-Aware Item-based Weighting_],
  [TIFU-KNN], [_Temporal Item Frequency-based User-kNN_],
  [UCI], [_University of California, Irvine_],
)
