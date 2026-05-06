#import "report-template.typ": report

#show: report.with(
  title: "Pending",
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

#outline(title: [ÍNDICE DE TABLAS], target: figure.where(kind: table)) 
#pagebreak()

// Body: Starts with Arabic 1
#set page(numbering: "1") 
#counter(page).update(1)

= Introducción
Introducción

= Block 1: Identification, singling out and linkability

The objective of this block is to evaluate the robustness of the datasets by attempting to re-identify individuals or infer sensitive information, proving that the mere removal of direct identifiers does not guarantee anonymity.

== Singling Out

Singling out is the ability to isolate some or all records which identify an individual in a dataset. This is often measured by the $k$-anonymity metric. A dataset is $k$-anonymous if every individual's record is indistinguishable from at least $k-1$ other records regarding certain Quasi-Identifiers (QID).

By indetifying the QIDs (Edad, Sexo, Código Postal) in ```bash 02_dataset_hospital.csv``` and count the frequency of each combination. Any combination with a count of 1 represents a singled-out individual.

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

Linkability occurs when an attacker can link two or more records, concerning the same or different entities, in the same or different datasets. This mimics the famous Narayanan-Shmatikov attack, where by combining publicly available data (Social Media) with a private database using shared Quasi-Identifiers (Edad, Ciudad) and partial identifiers (Iniciales), it is possible to uncover the real identities behind usernames.

The logic here is to perform an `inner join` between the social network dataset (```bash 03_dataset_red_social.csv```) and the main database (```bash 01_dataset_principal.csv```) using shared attributes. The following code snippets performs a normalization and alignment of the columns 'Edad' and 'Ciudad'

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

Inference happens when sensitive information about an individual can be deduced with high probability, even if the individual is not uniquely identified. This usually occurs when a $k$-anonymous group lacks $l$-diversity (i.e., all members of the group share the same sensitive attribute). In this case, it is analyzed a specific demographic group, women of age around 56–60, to determine the probability of a specific sensitive diagnosis "cáncer de mama", demonstrating that membership in a group can reveal private health status.

//Review this explanation 
By filetring the hospital data by QIDs and analyze the variety of the `Diagnostico` column. If a group has $k > 1$ but only 1 unique diagnosis, privacy is lost for the entire group.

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

