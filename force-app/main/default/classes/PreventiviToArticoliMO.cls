/**
* Autore:   Emanuele Martini
* Data:     21 Dicembre 2009
* Modifica: 08/04/2019 MRigamonti Porting Lightning
**/

public with sharing class PreventiviToArticoliMO
{
	private String idTrattativa;

	public Integer  numTot{get;set;}
	public Integer  numError{get;set;}
	public String   prevTot{get;set;}
	public String   prevErr{get;set;}
	public String   codPrev_codCliente{get;set;}
	public String	coloreTrattativaScuro{get;set;}
	public String	coloreiconaTrattativa{get;set;}
	public String	iconaTrattativa{get;set;}

	//public Trattativa__c trattativa{get;set;}
	public List<Z_Preventivo_Testata__c> prevTrovati{get;set;}

	public PreventiviToArticoliMO(ApexPages.StandardController controller)
	{
		try
		{
			//idTrattativa = ApexPages.currentPage().getParameters().get('idTrattativa');
			idTrattativa = controller.getId();
        	coloreTrattativaScuro = Cost.coloreTrattativaScuro;
        	coloreiconaTrattativa = Cost.coloreiconaTrattativa;
			iconaTrattativa = Cost.iconaTrattativa;

			//if(trattativa==null)
			//	trattativa = [SELECT Id, Name
			//				FROM Trattativa__c WHERE Id=:idTrattativa];
		}catch(Exception e)
		{
			SystemMessage.controllerError('PreventiviToArticoliMO', e);
		}
	}

	public PageReference findPreventivi()
	{
		try
		{
			if(codPrev_codCliente!=null && codPrev_codCliente!='' && codPrev_codCliente.length()>1)
			{
				List<List<SObject>> searchList = [FIND :codPrev_codCliente IN ALL FIELDS RETURNING
									Z_Preventivo_Testata__c (Name, Z_Cod_Cliente__c, Id)];
				List<Z_Preventivo_Testata__c> prevFind = (List<Z_Preventivo_Testata__c>)searchList[0];

				prevTrovati = [SELECT Z_Descr_Prev__c, Z_Data_Prev__c, Z_Cod_Cliente__c, Z_Account__c, Name, Z_Totale__c, OwnerId
							FROM Z_Preventivo_Testata__c WHERE Id IN :prevFind];
			}
			else
			{
				ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'Il campo di ricerca deve contenere più di un carattere.');
				ApexPages.addMessage(m);
			}

			return null;
		}
		catch(Exception e)
		{
			return SystemMessage.controllerError('PreventiviToArticoliMO', e);
		}
	}

	public PageReference findAll()
	{
		prevTrovati = [SELECT Z_Descr_Prev__c, Z_Data_Prev__c, Z_Cod_Cliente__c, Z_Account__c, Name, Z_Totale__c, OwnerId
						FROM Z_Preventivo_Testata__c];
		return null;
	}

	public PageReference cancel()
	{
		PageReference page = new PageReference('/'+idTrattativa);
		page.setRedirect(true);
		return page;
	}

	public PageReference aggiungiPreventivo()
	{
		PageReference page = null;

		try
		{
			String idPreventivo = ApexPages.currentPage().getParameters().get('idPreventivo');

			//Selezione tutti gli articoli in MO già presenti nella trattativa
			List<Z_Articoli_MO__c> artTrat = [SELECT Z_Righe_MDN__c, Z_Prodotto__c, Z_Prezzo_listino_RR__c, Z_Quantita__c, Trattativa__c
											FROM Z_Articoli_MO__c WHERE Trattativa__c=:idTrattativa];

			//Seleziono anche tutti i prodotti presenti nel preventivo
			/*List<Z_Preventivo_Posizione__c> artPrev = new List<Z_Preventivo_Posizione__c>();
			for(List<Z_Preventivo_Posizione__c> prevPos:[SELECT Z_Quantit__c, Z_Prodotto__c, Z_Prodotto__r.Z_Squadra__c, Z_Preventivo_Testata__c, Z_Sconto_1__c, Z_Sconto_2__c, Z_Sconto_3__c, Z_Aumento__c
														FROM Z_Preventivo_Posizione__c z
														WHERE Z_Prodotto__c<>null and Z_Preventivo_Testata__c=:idPreventivo])
			{
				artPrev.addAll(prevPos);
			}*/system.debug('aggiungiPreventivo::idPreventivo: '+idPreventivo);
			List<Z_Preventivo_Posizione__c> artPrev = [SELECT Z_Quantit__c, Z_Prodotto__c, Z_Prodotto__r.Z_Squadra__c, Z_Preventivo_Testata__c,
													Z_Sconto_1__c, Z_Sconto_2__c, Z_Sconto_3__c, Z_Aumento__c FROM Z_Preventivo_Posizione__c
													WHERE Z_Prodotto__c<>null AND Z_Preventivo_Testata__c=:idPreventivo];

			//Creo una mappa degli articoli MO presenti sulla trattativa utilizzando l'ID prodotto come chiave
			Map<Id,Z_Articoli_MO__c> mapArtTrat = new Map<Id,Z_Articoli_MO__c>();
			List<Z_Articoli_MO__c> newCorrectArtic = new List<Z_Articoli_MO__c>();
			for(Z_Articoli_MO__c articoloTrat: artTrat)
				mapArtTrat.put(articoloTrat.Z_Prodotto__c, articoloTrat);
			
            system.debug('mapArtTrat ' + mapArtTrat);
			//Ciclo gli articoli presenti sul preventivo
			for(Z_Preventivo_Posizione__c newArt: artPrev)
			{
               system.debug(' newArt.Z_Prodotto__c ' +  newArt.Z_Prodotto__c);
				//solo se gli articoli non sn già presenti li aggiungo
				if(!mapArtTrat.containsKey(newArt.Z_Prodotto__c))
				{
					Z_Articoli_MO__c temp = new Z_Articoli_MO__c();
					temp.Z_Prodotto__c = newArt.Z_Prodotto__c;
					temp.Z_Quantita__c = newArt.Z_Quantit__c;
					temp.Z_ScnPrev1__c = newArt.Z_Sconto_1__c;
					temp.Z_ScnPrev2__c = newArt.Z_Sconto_2__c;
					temp.Z_ScnPrev3__c = newArt.Z_Sconto_3__c;
					temp.Z_AumentoPrev__c = newArt.Z_Aumento__c;
					temp.Trattativa__c = idTrattativa;
					if(mapArtTrat.size()<1000)
					{
						newCorrectArtic.add(temp);
						mapArtTrat.put(newArt.Z_Prodotto__c,temp);
					}
					else
						throw new loadPreventivoException('Non è consentito caricare un numero maggiore di 1000 Articoli da preventivo.');
				}
			}

			/*List<Z_Preventivo_Posizione__c> pos = new List<Z_Preventivo_Posizione__c>();
			for(List<Z_Preventivo_Posizione__c> p: [Select Id From Z_Preventivo_Posizione__c z Where Z_Preventivo_Testata__c=:idPreventivo limit 100])
				pos.addAll(p);*/
			List<Z_Preventivo_Posizione__c> pos = [SELECT Id FROM Z_Preventivo_Posizione__c WHERE Z_Preventivo_Testata__c=:idPreventivo limit 100];

			numTot = pos.size();
			numError = 0;

			if(newCorrectArtic.size()>0)
			{
				VariabiliStatiche.runSelezioneArticoliMO = true;
				Database.SaveResult[] result = WithoutSharing_Utilities.insertArticoliMO(newCorrectArtic);

				for(Database.SaveResult sr:result)
				{
					if(!sr.isSuccess())
					{
						ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, sr.getErrors().get(0).getMessage());
						ApexPages.addMessage(m);
						numError++;
					}
				}

				this.createPreventivoAccociation(idPreventivo,false,idTrattativa);
				numError = numError+(numTot-artPrev.size());
			}

			Integer prevCaricati = Integer.valueOf(numTot)-Integer.valueOf(numError);
			ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.CONFIRM, (prevCaricati+' di '+numTot+' articoli da preventivo sono stati correttamente caricati.'));
			ApexPages.addMessage(m);

		}
		catch(System.QueryException e)
		{
			system.debug('FTeccezione 1 ' + e + ' ' + e.getStackTraceString());
			SystemMessage.controllerError('PreventiviToArticoliMO', e);
		}
		catch(loadPreventivoException e)
		{
			system.debug('FTeccezione 2 ' + e + ' ' + e.getStackTraceString());
			ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR, e.getMessage());
			ApexPages.addMessage(m);
		}
		catch(Exception e)
		{
			system.debug('FTeccezione 3 ' + e + ' ' + e.getStackTraceString());
			SystemMessage.controllerError('PreventiviToArticoliMO', e);
		}

		return page;
	}

	private void createPreventivoAccociation(String idPreventivo, Boolean sostituisci, String idTrattativa){
		system.debug('createPreventivoAccociation idTrattativa ' + idTrattativa);
		if(sostituisci)
		{
			List<Z_Preventivo_caricato__c> prevAssociati = [SELECT Id FROM Z_Preventivo_caricato__c WHERE Trattativa__c=:idTrattativa];
			delete prevAssociati;
		}

		Z_Preventivo_caricato__c newPrevAssociato = new Z_Preventivo_caricato__c();
		newPrevAssociato.Z_Preventivo__c = idPreventivo;
		newPrevAssociato.Trattativa__c = idTrattativa;

		WithoutSharing_Utilities.insertPreventivoCaricato(newPrevAssociato);
	}
}