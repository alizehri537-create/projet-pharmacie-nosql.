// Données
CREATE CONSTRAINT med_code IF NOT EXISTS FOR (m:Medicament) REQUIRE m.code IS UNIQUE;
UNWIND [['M001','Doliprane'],['M002','Aspégic'],['M003','Brufen'],['M004','Sintrom'],['M008','Zeclar'],['M009','Zocor'],['M012','Triatec'],['M013','Aldactone'],['M014','Diffu-K'],['M018','Plavix'],['M022','Tramal'],['M023','Prozac']] AS x MERGE (m:Medicament {code:x[0]}) SET m.nom=x[1];
UNWIND [['M004','M002','contre-indiquée','hémorragie'],['M004','M003','déconseillée','hémorragie'],['M009','M008','contre-indiquée','atteinte musculaire'],['M013','M014','contre-indiquée','hyperkaliémie'],['M012','M014','déconseillée','hyperkaliémie'],['M012','M013','précaution','hyperkaliémie'],['M022','M023','déconseillée','syndrome sérotoninergique'],['M018','M002','précaution','hémorragie']] AS x
MATCH (a:Medicament {code:x[0]}),(b:Medicament {code:x[1]}) MERGE (a)-[r:INTERAGIT_AVEC]->(b) SET r.niveau=x[2], r.risque=x[3];
// C1 : alerte IA sur une ordonnance
WITH ['M004','M002','M001'] AS o MATCH (a:Medicament)-[r:INTERAGIT_AVEC]->(b:Medicament) WHERE a.code IN o AND b.code IN o RETURN a.nom,b.nom,r.niveau,r.risque;
// C2 : interactions d'un médicament
MATCH (:Medicament {code:'M004'})-[r:INTERAGIT_AVEC]-(x) RETURN x.nom,r.niveau;
// C3 : associations contre-indiquées
MATCH (a)-[r:INTERAGIT_AVEC {niveau:'contre-indiquée'}]->(b) RETURN a.nom,b.nom,r.risque;
// C4 : médicaments les plus à risque
MATCH (m:Medicament)-[r:INTERAGIT_AVEC]-() RETURN m.nom,count(r) AS n ORDER BY n DESC, m.nom LIMIT 3;
// C5 : interactions indirectes (deux sauts)
MATCH p=(:Medicament {code:'M014'})-[:INTERAGIT_AVEC*2]-(x) RETURN x.nom, [n IN nodes(p) | n.nom] AS chemin;
