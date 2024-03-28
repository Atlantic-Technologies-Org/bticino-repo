/**
*	Autore: 			Andrea Borsani
*	Data creazione: 	07/04/2010
*	Descrizione:		Questa classe gestisce l'erogazione del MO per le trattative One Shot
*	Modifica:			07/07/2014:ABorsani: aggiunta gestione peso
*						10/10/2014:ABorsani: blocco erogazioni anni successivi
*						29/03/2019: MRigamonti Rework per Lightning/Trattative
**/
global class CodiceMaster_Mod3
{
    public CodiceMaster_Mod3(){}

    webservice static String erogaMO_OneShot(Id idTrattativa)
	{
    	Trattativa__c trat;
        List<Z_Righe_MDN__c> righe;
        Double impTotMO;
    	PageReference page=null;
    	String msg;
    	Savepoint sp;

    	try
		{
			/*
			BICSWITCHON: modificato controllo per le trattative oneshot, adesso si verifica il tipo trattativa Tipo_Trattativa__c= :Cost.NEGOZIAZIONE_01

			List<Trattativa__c> lstTrattative = [SELECT Id, Name, Sede_Invio_MO_NC__c, Erogazione_Terminata__c, Periodo_Dal__c
	                FROM Trattativa__c WHERE Id=:idTrattativa AND TrattativaOneShot__c=true LIMIT 1];
			*/

            List<Trattativa__c> lstTrattative = [SELECT Id, Name, Sede_Invio_MO_NC__c, Erogazione_Terminata__c, Periodo_Dal__c
	                FROM Trattativa__c WHERE Id=:idTrattativa AND Tipo_Trattativa__c= :Cost.NEGOZIAZIONE_01 LIMIT 1];
            System.debug('erogaMO::lstTrattative: '+lstTrattative);

            if(lstTrattative.size() != 1)
            {
                msg = ControlloAbilitazioneProfili.errMsgNoTratt;
            }
			else
			{
				trat = lstTrattative[0];
				impTotMO = 0;

				//10/10/2014:ABorsani:controllo se la trattativa attuale è valida per l'anno in corso
				Date dtToday = Date.today();
				integer currYear = dtToday.year();
				if(trat.Periodo_Dal__c.year()<=currYear)
				{
					//Recupero le righe One shot della trattativa
					righe = [SELECT Id,Z_Contributo__c FROM Z_Righe_MDN__c WHERE Trattativa__c=:idTrattativa];

					//Calcolo il totale dell'importo MO disponibile
					for(Z_Righe_MDN__C riga:righe)
						impTotMO += riga.Z_Contributo__c!=null?riga.Z_Contributo__c:0;

					if(!trat.Erogazione_Terminata__c)
					{
						if(impTotMO>0)
						{
							//Creo istanza del Codice Master e calcolo l'importo totale
							Z_Codice_Master__c codiceMaster = new Z_Codice_Master__c();
							codiceMaster.Z_Sede_Invio_MO__c = trat.Sede_Invio_MO_NC__c;
							codiceMaster.Z_Articoli_MO__c = false;
							codiceMaster.Z_Importo_MO_impegnato__c = impTotMO;

							sp = Database.setSavepoint();

							//Blindo la trattativa da future erogazioni
							trat.Erogazione_Terminata__c = true;
							update(trat);

							//Inserisco il Codice Master
							insert(codiceMaster);

							//Creo le istanze del legame tra la Trattativa e il Codice Master e la inserisco
							Z_Codici_Master_Trattative__c legamiCM_Trat = new Z_Codici_Master_Trattative__c(Trattativa__c	= trat.Id);
							legamiCM_Trat.Z_Codice_Master__c = codiceMaster.Id;
							legamiCM_Trat.Z_Importo__c = impTotMO;
							legamiCM_Trat.Z_Peso__c = 100;
							insert(legamiCM_Trat);

							msg = 'Erogazione completata con successo';

						}
						else
							msg = 'Errore: Importo di materiale omaggio pari a 0, impossibile erogare.';
					}
					else
						msg = 'Errore: Materiale omaggio non erogabile. È già stato raggiunto un sufficiente valore di erogato.';
				}
				else
					msg = 'Errore: È possibile erogare le trattative con data di inizio validità nell\'anno in corso o passato';
			}
    	}
		catch(DmlException e){	handleRollback(sp); msg = SystemMessage.getWellFormedMessage(e);
        }
		catch(Exception e) { handleRollback(sp); msg = ''+e;
        }

		return msg;
    }

    static void handleRollback(Savepoint sp)
	{
    	if(sp!=null)
	    	Database.rollback(sp);
    }
}