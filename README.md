# English Vowel Recognition (MATLAB)

Course project for ENCS431 Digital Signal Processing at Birzeit University (January 2021). It identifies which of the 13 English vowels was spoken in a /h-V-d/ word: *had, hade, hard, head, heard, heed, hid, hide, hoard, hod, hood, hudd, who'd*.

**Team:** Mohammad Ghabin, Noor Ahmad, Aseel Hababeh
**Supervisor:** Dr. Abualseoud Hanani

## Approaches and results

We tried three methods, each compared against 7 training recordings per word:

| Phase | Method | Accuracy |
|---|---|---|
| 1 | **Cross-correlation** in the time domain, against the mean correlation of each word's training set | 17% |
| 2 | **Spectrum shape.** 2048-point FFT magnitude spectrum (first half), smoothed with a 12th-order low-pass IIR filter (`designfilt`, 500 Hz stopband), then the nearest training recording by Euclidean distance. (A first version used only formants F1/F2 and did worse.) | **46%** |
| 3 | **MFCC + k-means.** 480-sample frames (`buffer(y,480,220)`), Hamming window, 256-point FFT, 18-band mel filter bank, log and 14 DCT coefficients, k-means (k = 4) per recording, nearest match | 10% |

Phase 2 was the best result and is in `phase2Final.m`. `Phase2Test1/2/3.m` are the variations I tried to raise it. The results are low. Cross-correlation struggles because the vowel doesn't start at the same time in every recording. In phase 3, `kmeans()` is called with one output, which returns each frame's cluster label rather than the cluster centroids, so the comparison is between label sequences instead of MFCC centroids. That is the likely reason it scored only 10%; `[~, C] = kmeans(features, 4)` would return the centroids. The project report's suggested next steps are more training samples and more work on the filter design, vowel cut range, window and number of mel filters.

`results-phase2-final-testing.txt` holds phase 2's predictions on the instructor's final test set (`data/FinalTesting`).

## Running

Open MATLAB in `src/` and run `phase2Final` (or `Phase1`, `Phase3`). The scripts read audio from `../data` relative to their own location. You need the Signal Processing Toolbox (`designfilt`, `buffer`, `xcorr`) and, for phase 3, the Statistics and Machine Learning Toolbox (`kmeans`).

```
data/
  training/<word>/*.wav   7 recordings per word
  testing/<word>/*.wav    3 held-out recordings per word
  FinalTesting/*.wav      unlabelled final test set from the instructor
src/
  Phase1.m                cross-correlation
  phase2Final.m           spectrum shape (best)
  Phase2Test1-3.m         phase 2 variations
  Phase3.m, myMFCC.m      MFCC + k-means
  LPF.m                   low-pass filter design
  fft2melmx.m, dist2.m    third-party helpers (see Credits)
```

## Credits

- `fft2melmx.m`: mel filter-bank weights from Dan Ellis's (Columbia University, LabROSA) MATLAB tools
- `dist2.m`: squared-distance helper from the Netlab toolbox (Ian T. Nabney)
- Speech-processing background: Haytham Fayek, [*Speech Processing for Machine Learning*](https://haythamfayek.com/2016/04/21/speech-processing-for-machine-learning.html), and Minh Do's [speaker recognition notes](http://www.ifp.illinois.edu/~minhdo/teaching/speaker_recognition/speaker_recognition.html)
