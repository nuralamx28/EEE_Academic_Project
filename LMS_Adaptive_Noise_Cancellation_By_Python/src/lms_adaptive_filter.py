import numpy as np
import matplotlib.pyplot as plt
import adaptfilt as adf

# 1. Experimental Parameters
M = 16
N = 200
f = 750
fs = 5000
mu_values = [1, 0.5, 0.05, 0.005, 0.0005, 0.00005]

# 2. Published Paper Results
paper_input_snr = 1.6306
paper_output_snr = np.array([0, 0.0071, 2.0155, -4.0776, -22.3150, -42.2459])

# 3. Time Vector
t = np.arange(N) / fs

# 4. Desired Signal: s(n)
s = np.sin(2 * np.pi * f * t)

# 5. Generate Reference Noise: X(n)
np.random.seed(42)
X = np.random.randn(N)

# 6. Generate Noise: v(n)
target_noise_power = np.mean(s ** 2) / (10 ** (paper_input_snr / 10))
reference_noise_power = np.mean(X ** 2)
noise_amplitude = np.sqrt(target_noise_power / reference_noise_power)
v = noise_amplitude * X

# 7. Primary / Noisy Signal: d(n)
d = s + v

# 8. SNR Calculation Function
def calculate_snr(signal, noise):
    signal_power = np.mean(signal ** 2)
    noise_power = np.mean(noise ** 2)
    return 10 * np.log10(signal_power / noise_power)

# 9. Input SNR
input_noise = d - s
input_snr = calculate_snr(s, input_noise)

# 10. LMS Adaptive Noise Cancellation
output_snr_values = []
estimated_noise_values = []
output_signal_values = []
squared_error_values = []

for mu in mu_values:
    # LMS adaptive filter
    # y = estimated noise, e = noise-cancelled output, W = filter weights
    y, e, W = adf.lms(X, d, M, mu)

    # adaptfilt returns N-M+1 samples
    desired_output = s[M - 1:]

    # Output residual: residual = desired signal - LMS output
    output_residual = desired_output - e

    # Output SNR
    output_snr = calculate_snr(desired_output, output_residual)

    # Store results
    output_snr_values.append(output_snr)
    estimated_noise_values.append(y)
    output_signal_values.append(e)
    squared_error_values.append(e ** 2)

# 11. Convert Results to NumPy Arrays
output_snr_values = np.array(output_snr_values)

# 12. Find Best Step Size
best_index = np.argmax(output_snr_values)
best_mu = mu_values[best_index]
best_output_snr = output_snr_values[best_index]

# 13. Print Results
print("Input SNR =", input_snr, "dB")

print("\nPublished Paper Results:")
print("Best Paper mu =", mu_values[np.argmax(paper_output_snr)])
print("Best Paper Output SNR =", np.max(paper_output_snr), "dB")

print("\nPython Results:")
print("Best Python mu =", best_mu)
print("Best Python Output SNR =", best_output_snr, "dB")

print("\nAll Output SNR Results:")
for i in range(len(mu_values)):
    print("mu =", mu_values[i], "-> Output SNR =", output_snr_values[i], "dB")

# 14. Plot 1: Desired Signal and Noisy Signal 
plt.figure(figsize=(10, 6))

plt.subplot(2, 1, 1)
plt.plot(t, s, label="Desired Signal s(n)", color="#1f77b4")
plt.title("Desired Signal s(n)")
plt.ylabel("Amplitude")
plt.grid(True)
plt.legend(loc="upper right")

plt.subplot(2, 1, 2)
plt.plot(t, d, label="Noisy Signal d(n)", color="#ff7f0e", alpha=0.7)
plt.title("Noisy Signal d(n)")
plt.xlabel("Time (s)")
plt.ylabel("Amplitude")
plt.grid(True)
plt.legend(loc="upper right")
plt.tight_layout()
plt.show()


# 15. Plot 2: Desired Signal, Noisy Signal and LMS Output
mu_index = mu_values.index(0.05)
y_mu_005 = estimated_noise_values[mu_index]
e_mu_005 = output_signal_values[mu_index]

plt.figure(figsize=(10, 8))

plt.subplot(3, 1, 1)
plt.plot(t[M - 1:], desired_output, label="Desired Signal s(n)", color="#1f77b4")
plt.title("Desired Signal s(n)")
plt.ylabel("Amplitude")
plt.grid(True)
plt.legend(loc="upper right")

plt.subplot(3, 1, 2)
plt.plot(t, d, label="Noisy Signal d(n)", color="#ff7f0e", alpha=0.7)
plt.title("Noisy Signal d(n)")
plt.ylabel("Amplitude")
plt.grid(True)
plt.legend(loc="upper right")

plt.subplot(3, 1, 3)
plt.plot(t[M - 1:], e_mu_005, label="LMS Output e(n)", color="#2ca02c")
plt.title("LMS Adaptive Output e(n) for mu = 0.05")
plt.xlabel("Time (s)")
plt.ylabel("Amplitude")
plt.grid(True)
plt.legend(loc="upper right")
plt.tight_layout()
plt.show()

# 16. Plot 3: Squared Error for mu = 0.05
plt.figure(figsize=(10, 5))
plt.plot(t[M - 1:], squared_error_values[mu_index])
plt.xlabel("Time (s)")
plt.ylabel("Squared Error")
plt.title("Squared Error Convergence for mu = 0.05")
plt.grid()
plt.show()

# 17. Plot 4: Published Paper vs Python SNR
plt.figure(figsize=(10, 5))
plt.semilogx(mu_values, paper_output_snr, marker="o", label="Published Paper")
plt.semilogx(mu_values, output_snr_values, marker="s", label="Python Implementation")
plt.xlabel("Step Size mu")
plt.ylabel("Output SNR (dB)")
plt.title("Output SNR vs Step Size mu")
plt.legend()
plt.grid()
plt.show()