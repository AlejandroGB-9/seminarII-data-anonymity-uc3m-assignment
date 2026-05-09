#import "report-template.typ": report

#show: report.with(
  title: "Privacy, Anonymity and AI Risks Course",
  subject: "Seminar II",
  authors: (
    "Alejandro García - 100451059",
  ),
)

#show link: set text(fill: blue)

#show table: set text(size: 9.5pt)
#set table(
  align: (x, y) => if y == 0 { center } else { left },
  inset: (x: 8pt, y: 4pt),
  stroke: (x, y) => if y <= 1 { (top: 0.5pt) },
)

#outline(title: [ÍNDICE GENERAL], indent: auto) 
#pagebreak()

#outline(title: [ÍNDICE DE FIGURAS], target: figure.where(kind: image)) 
#pagebreak()

//#outline(title: [ÍNDICE DE TABLAS], target: figure.where(kind: table)) 
//#pagebreak()

// Body: Starts with Arabic 1
#set page(numbering: "1") 
#counter(page).update(1)

= Introduction

Been presented with a variety of talks and seminars covering different security topics. Among these, the seminar focused on privacy and anonymity was selected as the core of this work. Its choice is driven by the sheer relevance of the *privacy paradox*, the tension between the massive utility of data in modern systems and the inherent fragility of the individuals behind that data.

This project serves as a comprehensive technical audit, transitioning from the mindset of an attacker to that of a privacy engineer. By utilizing synthetic datasets modeled after real Spanish demographic distributions, it has been systematically explored how easily "anonymized" data can be reversed and how mathematical safeguards can be implemented to prevent such leaks.

= Block 1: Identification, singling out and linkability

== Singling Out

Singling out is the ability to isolate some or all records which identify an individual in a dataset. This is often measured by the $k$-anonymity metric. A dataset is $k$-anonymous if every individual's record is indistinguishable from at least $k-1$ other records regarding certain Quasi-Identifiers (QID).

By indetifying the QIDs (`edad`, `sexo`, `codigo_postal`) in ```bash 02_dataset_hospital.csv``` and count the frequency of each combination. Any combination with a count of 1 represents a singled-out individual.

```python
	import pandas as pd

	# Load dataset
	df_hospital = pd.read_csv('02_dataset_hospital.csv')

	# Quasi-Identifiers (QIDs)
	qids = ['edad', 'sexo', 'codigo_postal']

	# Calculate k-anonymity for each group
	k_counts = df_hospital.groupby(qids).size().reset_index(name='k_value')

	# Identify singled-out individuals (k=1)
	singled_out = k_counts[k_counts['k_value'] == 1]

	print()
	print("#"*40)
	print("Block 1: Singling Out")
	print("#"*40)
	print(f"Total unique combinations: {len(k_counts)}")
	print(f"Number of singled-out individuals: {len(singled_out)}")
	print(f"Singling out risk: {(len(singled_out) / len(df_hospital)) * 100:.2f}%")
	print()
```

#figure(
	image("images/block1-single-out-results.png", width:50%),
	caption: "Singling Out Results",
)<block1-single-out-results>

== Linkability

Linkability occurs when an attacker can link two or more records, concerning the same or different entities, in the same or different datasets. This mimics the Narayanan-Shmatikov attack, where by combining publicly available data (social media) with a private database using shared Quasi-Identifiers (`edad`, `ciudad`) and partial identifiers, it is possible to uncover the real identities behind usernames.

The logic here is to perform an *inner join* between the social network dataset (```bash 03_dataset_red_social.csv```) and the main database (```bash 01_dataset_principal.csv```) using shared attributes. The following code snippet performs a normalization and alignment of the columns `edad` and `ciudad`.

```python
	import pandas as pd

	# Load datasets
	df_social = pd.read_csv('03_dataset_red_social.csv')
	df_main = pd.read_csv('01_dataset_principal.csv')

	# Create a matching column with the new formated name and initials
	df_main['nombre_formato_social'] = df_main['nombre'] + " " + df_main['apellido1'].str[0] + "."

	# Linkability using age, city, and the formatted Name
	linked_data = pd.merge(
	    df_social, 
	    df_main, 
	    left_on=['edad_aprox', 'ciudad', 'nombre_publico'], 
	    right_on=['edad', 'ciudad', 'nombre_formato_social']
	)

	# Metrics - how many UNIQUE usernames from the social network were linked
	unique_reidentified = linked_data['username'].nunique()
	success_rate = (unique_reidentified / len(df_social)) * 100

	print()
	print("#"*40)
	print("Block 1: Linkability")
	print("#"*40)
	print(f"Total social profiles analyzed: {len(df_social)}")
	print(f"Unique individuals re-identified: {unique_reidentified}")
	print(f"Linkability Success Rate: {success_rate:.2f}%")
	print()
```

#figure(
	image("images/block1-linkability-results.png", width:50%),
	caption: "Linkability Results",
)<block1-linkability-results>

== Inference

Inference happens when sensitive information about an individual can be deduced with high probability, even if the individual is not uniquely identified. This usually occurs when a $k$-anonymous group lacks $l$-diversity, or all members of the group share the same sensitive attribute. In this case, it is analyzed a specific demographic group, women of age around 56–60, to determine the probability of a specific sensitive diagnosis "cáncer de mama", demonstrating that membership in a group can reveal private health status.

```python
	import pandas as pd

	# Load dataset
	df_hospital = pd.read_csv('02_dataset_hospital.csv')

	# Target group definition
	target_group = df_hospital[
	    (df_hospital['sexo'] == 'F') & 
	    (df_hospital['edad'] >= 56) & 
	    (df_hospital['edad'] <= 60)
	]

	# Count with the specific diagnosis
	target_diagnosis = "Cáncer de mama"
	affected_in_group = target_group[target_group['diagnostico'] == target_diagnosis]

	# Metrics - percentage calculation
	if len(target_group) > 0:
	    inference_pct = (len(affected_in_group) / len(target_group)) * 100
	else:
	    inference_pct = 0

	print()
	print("#"*40)
	print("Block 1: Inference")
	print("#"*40)
	print(f"Total women in age group 56-60: {len(target_group)}")
	print(f"Women with '{target_diagnosis}': {len(affected_in_group)}")
	print(f"Inference Probability: {inference_pct:.2f}%")
	print()
```

#figure(
	image("images/block1-inference-results.png", width:50%),
	caption: "Inference Results",
)<block1-inference-results>

= Block 2: Protection Techniques

== Generalization & Suppression ($k$-Anonymity)

To achieve $k$-anonymity, the "granularity" of QIDs has to be reduced so that each individual mask within a crowd of at least $k$ people. For that the generalization intents to replace specific values with broader ranges, age 37 becomes "`30-40`", and the suppression requires to delete records that remain unique after generalization to ensure the $k$ threshold is met.

In this case, with the transformation of the `edad` and `codigo_postal` columns in ```bash 02_dataset_hospital.csv``` and measure how many records are lost (suppression) to reach various $k$ levels. To measure the cost of $k$-anonymity, it is calculated the percentage of records that must be suppressed (deleted) to satisfy the $k$ requirement. As $k$ increases, more records usually fail to meet the group size, leading to higher utility loss. 

```python
	import pandas as pd
	import matplotlib.pyplot as plt

	df_hosp = pd.read_csv('02_dataset_hospital.csv')

	def evaluate_k_anonymity(df, k_target):
	    df_temp = df.copy()
	    
	    # Generalization
	    df_temp['edad'] = (df_temp['edad'] // 10 * 10).astype(str) + "-" + (df_temp['edad'] // 10 * 10 + 9).astype(str)
	    df_temp['codigo_postal'] = df_temp['codigo_postal'].astype(str).str[:3]
	    
	    qids = ['edad', 'codigo_postal', 'sexo']
	    
	    # Group sizes
	    counts = df_temp.groupby(qids).size().reset_index(name='group_size')
	    
	    # Suppression - only keep groups >= k_target
	    valid_groups = counts[counts['group_size'] >= k_target]
	    df_anon = pd.merge(df_temp, valid_groups[qids], on=qids)
	    
	    # Metrics
	    k_min = valid_groups['group_size'].min() if not valid_groups.empty else 0
	    k_mean = valid_groups['group_size'].mean() if not valid_groups.empty else 0
	    suppression_pct = ((len(df_temp) - len(df_anon)) / len(df_temp)) * 100
	    
	    return k_min, k_mean, suppression_pct, df_anon

	# K range analysis
	k_values = [1, 2, 5, 10, 20]
	results = [evaluate_k_anonymity(df_hosp, k) for k in k_values]

	k_mins, k_means, losses, _ = zip(*results)

	# Results table
	print(f"{'Target k':<10} | {'Min k':<8} | {'Mean k':<8} | {'Utility Loss (%)':<15}")
	for i, k in enumerate(k_values):
	    print(f"{k:<10} | {k_mins[i]:<8} | {k_means[i]:<8.2f} | {losses[i]:<15.2f}")

	# Figure visualization - k vs. Utility Loss
	plt.figure(figsize=(8, 5))
	plt.plot(k_values, losses, marker='o', linestyle='-', color='crimson')
	plt.title('k-Anonymity: Privacy vs. Utility Loss')
	plt.xlabel('Target k Value')
	plt.ylabel('% Records Suppressed (Utility Loss)')
	plt.grid(True)
	plt.savefig('k_utility_plot.png')
	plt.close()
```

#figure(
	image("images/block2-gen-supress-k-anonimity-results.png", width:50%),
	caption: "Generalization & Suppression - k-Anonymity Results",
)<block2-gen-supress-k-anonimity-results>

#figure(
	image("images/block2-gen-supress-k-anonimity-visual.png", width:60%),
	caption: "Generalization & Suppression - k-Anonymity Visualization",
)<block2-gen-supress-k-anonimity-visual>

== $l$-Diversity Analysis

In theory $k$-anonymity prevents identification but not inference. If a $k$-anonymous group ($k=10$) all have the same diagnosis, their privacy is still compromised. $l$-diversity ensures that each group contains at least $l$ well-represented sensitive values. For that it is analyzed the groups formed previously to see how many unique diagnoses they contain.

It is used $k=5$ as it is the standard threshold where $k$-anonymity is often considered sufficiently protected against identification, making it the exact point to prove that inference is still possible even when identification is prevented. If a group of 5 people all have the same diagnosis, an attacker knows their status with 100% certainty, even if they don't know which specific person in that group is which.

```python 
	# Use k=5 anonymized dataframe
	_, _, _, df_k5 = evaluate_k_anonymity(df_hosp, 5)

	# l-diversity for each group
	l_diversity = df_k5.groupby(['edad', 'codigo_postal', 'sexo'])['diagnostico'].nunique()

	# Identify groups where l < 2 - Homogeneous groups
	vulnerable_groups = l_diversity[l_diversity < 2]

	print()
	print("#"*60)
	print("Block 2: l-Diversity Analysis")
	print("#"*60)
	print(f"Total groups with k>=5: {len(l_diversity)}")
	print(f"Groups failing l-diversity (l < 2): {len(vulnerable_groups)}")
	print()
```

#figure(
	image("images/block2-l-diversity-analysis-results.png", width:50%),
	caption: "l-diversity Analysis Results",
)<block2-l-diversity-analysis-results>

== Basic Differential Privacy

Unlike $k$-anonymity, Differential Privacy (DP) provides a mathematical guarantee that the presence or absence of a single individual in the dataset does not significantly change the outcome of a query. This is achieved by adding controlled statistical noise, also known as Laplace noise. Here $ε$ (Epsilon) is known as the privacy budget. The smaller $ε$ the more noise, more privacy, but less accuracy and less utility.

By calculating the average salary by province from the dataset and then injecting (Laplace) noise it is achieved. Know that in this scenario, RMSE changes everytime the code is executed as it adds stochastic noise with a different set of random numbers, which delivers randomness to prevent an attacker from averaging out multiple queries to find the real value.

```python
	import numpy as np

	df_main = pd.read_csv('01_dataset_principal.csv')

	print()
	print("#"*60)
	print("Block 2: Basic Differential Privacy")
	print("#"*60)

	def run_dp_simulation(epsilons):
	    real_avg = df_main.groupby('provincia')['salario_anual_euros'].mean()
	    
	    # Sensitivity - the max change one record can cause to the mean
	    sensitivity = (df_main['salario_anual_euros'].max() - df_main['salario_anual_euros'].min()) / len(df_main)
	    
	    rmse_results = []
	    
	    for eps in epsilons:
		scale = sensitivity / eps
		# Laplace - add noise to the real values
		noise = np.random.laplace(0, scale, size=len(real_avg))
		dp_avg = real_avg + noise
		
		rmse = np.sqrt(((real_avg - dp_avg) ** 2).mean())
		rmse_results.append(rmse)
		print(f"Epsilon: {eps:<5} | RMSE: {rmse:<10.2f} Euros")
	    
	    print()
	    
	    return rmse_results

	eps_list = [0.1, 1, 10]
	errors = run_dp_simulation(eps_list)

	# Visualization
	plt.figure(figsize=(8, 5))
	plt.bar([str(e) for e in eps_list], errors, color='skyblue')
	plt.title('Differential Privacy: Error (RMSE) vs. Epsilon')
	plt.xlabel('Privacy Budget (Epsilon - Higher is less private)')
	plt.ylabel('RMSE (Utility Cost in Euros)')
	plt.savefig('dp-epsilon-vs-rmse.png')
	plt.close()
```

#figure(
	image("images/block2-dp-epsilon-real-vs-rmse-results.png", width:50%),
	caption: "Basic Differential Privacy Results",
)<block2-dp-epsilon-real-vs-rmse-results>

#figure(
	image("images/block2-dp-epsilon-real-vs-rmse-visual.png", width:60%),
	caption: "Basic Differential Privacy Visualization",
)<block2-dp-epsilon-real-vs-rmse-visual>

It is asked what the total $ε$ is if 100 queries are done with $ε = 0.1$ each. It is to know that as $k$ increases, the number of records that have to be deleted (suppressed) increases, directly reducing the statistical representative power of the data, while DP costs precision (noise). Even with high $k$, if the data isn't $l$-diverse, sensitive information can still be leaked through group homogeneity. 

If run 100 queries on the same dataset with $ε= 0.1$, the total leakage is $ε= 10$ which results in low privacy, minimal noise, accurate results with more individual contribution exposure. The number of queries have to be tracked overtime to prevent this issue.

= Block 3: Risk, Utility and Mobility

== Uniqueness in Mobility Patterns

Based on the research by de Montjoye et al. (2013), human mobility is highly trace-unique. Even with low-resolution data, location of the cell tower and date, only a few spatio-temporal points are needed to uniquely identify an individual within a massive dataset. This proves that anonymized location traces are often just pseudonymized and easily reversible.

For each user, it is extracted the first $N$ movement events, then defined a point as a combination of `antena_id` (spatial) and `fecha` (temporal). Finally, count how many users have a unique sequence of $N$ points. Human behavior is not random, most people have highly specific routines. The combination of even a few low-resolution data points creates a digital fingerprint.

```python
	import pandas as pd
	import numpy as np
	import matplotlib.pyplot as plt

	df_mov = pd.read_csv('04_dataset_movilidad.csv')

	def get_uniqueness_metric(df, n_points, spatial_mode='high', temporal_mode='high'):
	    df_temp = df.sort_values(['id_anonimo', 'timestamp']).groupby('id_anonimo').head(n_points).copy()
	    
	    # Spatial Resolution
	    if spatial_mode == 'high':
		loc = df_temp['antena_id']
	    else: # Degraded: lat/long rounded to 1 decimal
		loc = df_temp['latitud'].round(1).astype(str) + df_temp['longitud'].round(1).astype(str)
		
	    # Temporal Resolution
	    if temporal_mode == 'high':
		time = df_temp['fecha']
	    else: # Degraded: 12 hour buckets
		time = df_temp['fecha'] + "_" + np.where(df_temp['hora'] < 12, 'AM', 'PM')
	    
	    df_temp['point'] = loc + "|" + time
	    traces = df_temp.groupby('id_anonimo')['point'].apply(tuple)
	    counts = traces.value_counts()
	    unique_ids = counts[counts == 1].index
	    
	    return (traces[traces.isin(unique_ids)].count() / df['id_anonimo'].nunique()) * 100

	# High vs Degraded Resolution
	n_range = [1, 2, 3, 4, 5]
	high_res = [get_uniqueness_metric(df_mov, n) for n in n_range]
	degraded_res = [get_uniqueness_metric(df_mov, n, 'low', 'low') for n in n_range]

	# Find 95% intersection
	n_95 = next(n for n, val in zip(n_range, high_res) if val >= 95)

	plt.figure(figsize=(10, 6))
	plt.plot(n_range, high_res, 'o-', label='High Resolution', color='red')
	plt.plot(n_range, degraded_res, 's--', label='Degraded Resolution', color='blue')
	plt.axhline(y=95, color='gray', linestyle=':', label='95% Identification Threshold')
	plt.title(f'Mobility Uniqueness: High vs Degraded Resolution\n95% Threshold reached at N={n_95}')
	plt.xlabel('Number of Spatio-Temporal Points (N)')
	plt.ylabel('% Unique Users')
	plt.legend()
	plt.grid(True, alpha=0.3)
	plt.savefig('uniquiness-mobility-montjoye.png')
	plt.close()

	print()
	print("#"*60)
	print("Block 3: Uniqueness in Mobility Patterns")
	print("#"*60)
	print("High Resolution")
	print("-"*60)
	for n, res in zip(n_range, high_res):
	    print(f"With {n} points, {res:.2f}% of users are unique.")

	print("-"*60)
	print("Degraded Resolution")
	print("-"*60)
	for n, res in zip(n_range, degraded_res):
	    print(f"With {n} points, {res:.2f}% of users are unique.")
```

#figure(
	image("images/block3-resolution-user-uniqueness.png", width:50%),
	caption: "Uniqueness in Mobility Patterns Results",
)<block3-resolution-user-uniqueness>

#figure(
	image("images/block3-uniquiness-mobility-montjoye-resolutions.png", width:70%),
	caption: "Basic Differential Privacy Visualization",
)<block3-uniquiness-mobility-montjoye-resolutions>

The 95% conclusion is reached by observing the intersection of the uniqueness curve and the 95% horizontal line. If $N=3$ yields $>95\%$ uniqueness, it is concluded that knowing just three locations of a user at specific times is sufficient to identify them. 

If for mitigation, by degrading resolution, instead of using the exact `antena_id`, using rounded GPS coordinates, which groups users into larger geographic cells, and use larger buckets like "`AM`" and "`PM`" instead of exact dates or times. And even though degrading the resolution lowers the identification rate for $N=1$ or $2$, the uniqueness still climbs rapidly as $N$ increases proving that generalization is often an insufficient defense for high-frequency location data.

== Hashing and Pseudonymization Risks

Assuming that hashing an identifier, like the DNI, anonymizes it is a mistake. Because the input space of IDs is small and predictable, an attacker can pre-compute all possible hashes, a rainbow table, and reverse the process immediately.

```python
	import hashlib
	import hmac
	import time

	df_main = pd.read_csv('01_dataset_principal.csv')

	def simple_sha256(text):
	    return hashlib.sha256(str(text).encode()).hexdigest()

	def hmac_sha256(text, key):
	    return hmac.new(key.encode(), str(text).encode(), hashlib.sha256).hexdigest()

	# Trivial pseudonymization
	df_main['dni_hashed'] = df_main['dni'].apply(simple_sha256)

	# Pseudonymization with salt/SK
	secret_key = "uc3m-privacy-course-super-secret-key"
	df_main['dni_hmac'] = df_main['dni'].apply(lambda x: hmac_sha256(x, secret_key))

	print()
	print("#"*60)
	print("Block 3: Hashing and Pseudonymization Risks")
	print("#"*60)
	print("DNI Comparative")
	print("-"*60)
	print("Original DNI vs Hashed SHA-256 vs HMAC SHA-256 + SK:")
	print(df_main[['dni', 'dni_hashed', 'dni_hmac']].head())
	
	print("-"*60)
	print("Trivial Brute-Force Attack Trial")
	print("-"*60)

	target_hash = hashlib.sha256("97976094G".encode()).hexdigest() 

	def brute_force_dni(target_hash):
	    letters = "TRWAGMYFPDXBNJZSQVHLCKE"
	    print(f"Starting brute-force for hash: {target_hash}...")
	    
	    for i in range(00000000, 100000000):
		dni_num = f"{i}"
		# Calculate DNI letter
		letter = letters[int(dni_num) % 23]
		full_dni = dni_num + letter
		
		if hashlib.sha256(full_dni.encode()).hexdigest() == target_hash:
		    return full_dni
	    return None
	start_time = time.time()
	found_dni = brute_force_dni(target_hash)
	end_time = time.time()
	print(f"Success! Re-identified DNI: {found_dni} in {(end_time - start_time):.2f} seconds")
```

#figure(
	image("images/block3-hash-pseudoanymize-results.png", width:80%),
	caption: "Hashing and Pseudonymization Risks Results",
)<block3-hash-pseudoanymize-results>

There are only $10^8$ possible numeric combinations for a DNI, which translates into low entropy. A modern computer can hash all of them in seconds. The AEPD notes that hashing is a pseudonymization technique, not an anonymization technique as demonstrated in the brute-force demonstration. If the underlying data is $k=1$ (unique), the hash remains $k=1$. Even with the use of salts, to be considered truly anonymous, the hashing must be combined with $k$-anonymity, grouping several people under the same hash, or other techniques to add noise.

= Block 4: AI and Privacy - The LLM and High-Risk Systems Case

== High-Risk AI & Art. 10 of the AI Act: Credit Scoring

Supposing a financial institution trains a credit scoring model using `01_dataset_principal.csv`. Under the EU AI Act, systems used to evaluate credit worthiness are classified as *high-risk AI systems*.

- *Data Governance (Art. 10.2)*: The training, validation, and testing datasets must be subject to strict governance. This includes assessing the suitability of the data. Using `salario_anual_euros` is relevant, but using `religion` or `orientacion_sexual` is likely a violation of the purpose limitation.

- *Bias Detection and Correction (Art. 10.2.f & 10.5)*: The Act requires an examination of possible biases that are likely to affect the health and safety of persons or lead to discrimination. If the model inadvertently uses `nacionalidad` or `codigo_postal` as a proxy for socioeconomic status, it could lead to discriminatory lending, redlining.

- *Special Categories of Data (Art. 10.5)*: Processing sensitive data (Art. 9 GDPR) is generally prohibited unless strictly necessary for bias correction. If `01_dataset_principal.csv` is used, the institution must prove that the objective, ensuring the model isn't biased against a specific group, could not be achieved using anonymized or synthetic data.

== Training Risks: Memorization and Divergence Attacks

If a medical LLM is trained on the "anonimized" diagnoses in `02_dataset_hospital.csv`, there is a risk that the model memorizes specific records instead of learning general medical patterns.

LLMs are known to memorize rare data points known as outliers. In `02_dataset_hospital.csv`, a patient with a very rare diagnosis in a small area given `codigo_postal` is a high-memorization target. An attacker could query the model to reveal this sensitive information.

Researchers discovered that by forcing an LLM to repeat a specific word indefinitely, the model sometimes diverges from its standard conversational alignment and begins emitting training data verbatim. If the training set included the hospital dataset without proper protection, the model might leak real medical records or DNI-hash pairings.

== Applicable Defenses and Mitigation Strategies

To develop "Privacy-Preserving AI," several techniques should be applied to the datasets used in these practices:

1. *DP-SGD (Differentially Private Stochastic Gradient Descent)*: An splendid standard for training. The gradients are add up with  noise to during the learning process, ensuring that the final model does not depend heavily on any single individual record from the dataset.

2. *Deduplication*: Removing duplicate or highly similar records prevents the model from over-learning, and thus memorizing, specific entries.

3. *Federated Learning*: Instead of moving the hospital data `02_dataset_hospital.csv` to a central server, the model is trained locally at the hospital, and only the mathematical updates are shared.

4. *Synthetic Data*: Using purely synthetic data for training eliminates the risk of leaking real identities, provided the synthetic generator itself doesn't memorize the seeds.

5. *Machine Unlearning*: Developing methods to force the model to forget specific records if a user exercises their *Right to be Forgotten* (Art. 17 GDPR).