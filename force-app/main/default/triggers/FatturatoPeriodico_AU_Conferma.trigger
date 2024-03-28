/**
* Emanuele Martini
* Data: 30 Giugno 2009
**/

trigger FatturatoPeriodico_AU_Conferma on Z_Fatturato_Periodo__c (after update) 
{
    //try
    //{
        if(!TriggerUtilities.isDisableForUser()) 
        {
            List<Z_Fatturato_Periodo__c> fatt = Trigger.new;
            Map<Id,Z_Fatturato_Periodo__c> mapOld = Trigger.oldMap;
            List<Id> idRighe = new List<Id>();
            for(Z_Fatturato_Periodo__c currFatt: fatt)
                 idRighe.add(currFatt.Z_Righe_MDN__c);
            
            //12/10/2010:ABorsani: aggiunto campo Z_Fatt_Pot__c
            Map<Id, Z_Righe_MDN__c> righe = new Map<Id, Z_Righe_MDN__c>([Select Id, Name, Z_Fatt_eff__c, Z_GG_Rif__c,Z_Fatt_Pot__c From Z_Righe_MDN__c Where Id IN :idRighe]);
            Map<Id,Z_Righe_MDN__c> upRighe = new Map<Id,Z_Righe_MDN__c>();
            
            for(Z_Fatturato_Periodo__c currFatt: fatt)
            {
            //	system.debug('$$$ currFatt '+currFatt);
            	/*system.debug('$$$ Trigger.oldMap.get(currFatt.Id).Z_Confermato__c '+Trigger.oldMap.get(currFatt.Id).Z_Confermato__c+
            		+' Trigger.oldMap.get(currFatt.Id).Z_Fatt_Pot__c '+Trigger.oldMap.get(currFatt.Id).Z_Fatt_Pot__c +
            		' currFatt.Z_Fatt_Pot__c '+currFatt.Z_Fatt_Pot__c);
            	*/
                if(currFatt.Z_Confermato__c && Trigger.oldMap.get(currFatt.Id).Z_Confermato__c!=currFatt.Z_Confermato__c && currFatt.Z_Fatturato_Effettivo__c!=null && currFatt.Z_Data_Attivazione__c==null)
                {   
                	/*system.debug('$$$ EFFETTIVO righe.get(currFatt.Z_Righe_MDN__c).Z_Fatt_eff__c '+ righe.get(currFatt.Z_Righe_MDN__c).Z_Fatt_eff__c+
                		' - mapOld.get(currFatt.Id).Z_Fatturato_Effettivo__c '+ mapOld.get(currFatt.Id).Z_Fatturato_Effettivo__c+
                		' - currFatt.Z_Fatturato_Effettivo__c '+currFatt.Z_Fatturato_Effettivo__c);
                		
                	system.debug('$$$ POT righe.get(currFatt.Z_Righe_MDN__c).Z_Fatt_Pot__c '+ righe.get(currFatt.Z_Righe_MDN__c).Z_Fatt_Pot__c+
                		' - mapOld.get(currFatt.Id).Z_Fatt_Pot__c '+ mapOld.get(currFatt.Id).Z_Fatt_Pot__c+
                		' - currFatt.Z_Fatt_Pot__c '+currFatt.Z_Fatt_Pot__c);
                	*/	
                    if(!upRighe.containsKey(currFatt.Z_Righe_MDN__c))
                    {
                        Z_Righe_MDN__c riga = righe.get(currFatt.Z_Righe_MDN__c);
                        //temp.Z_Fatt_eff__c = temp.Z_Fatt_eff__c==null?0:temp.Z_Fatt_eff__c + currFatt.Z_Fatturato_Effettivo__c;
                        riga.Z_Fatt_eff__c = (riga.Z_Fatt_eff__c==null?0:riga.Z_Fatt_eff__c) + currFatt.Z_Fatturato_Effettivo__c 
                        					- (mapOld.get(currFatt.Id).Z_Fatturato_Effettivo__c==null? 0 : mapOld.get(currFatt.Id).Z_Fatturato_Effettivo__c);
                        
                        //system.debug('$$$ riga.Z_Fatt_eff__c '+riga.Z_Fatt_eff__c);					
                        riga.Z_Fatt_Pot__c = (riga.Z_Fatt_Pot__c==null? 0: riga.Z_Fatt_Pot__c) + (currFatt.Z_Fatt_Pot__c==null? 0: currFatt.Z_Fatt_Pot__c)
                        										-(mapOld.get(currFatt.Id).Z_Fatt_Pot__c==null? 0: mapOld.get(currFatt.Id).Z_Fatt_Pot__c);
                        //12/10/2010:ABorsani:aggiunta istruzione
                        //temp.Z_Fatt_Pot__c = 0;
                        upRighe.put(riga.Id, riga);
                    }else
                    {
                        //upRighe.get(currFatt.Z_Righe_MDN__c).Z_Fatt_eff__c += currFatt.Z_Fatturato_Effettivo__c;
                        
                        Z_Righe_MDN__c riga = upRighe.get(currFatt.Z_Righe_MDN__c);
                        riga.Z_Fatt_eff__c = (riga.Z_Fatt_eff__c==null?0:riga.Z_Fatt_eff__c) + currFatt.Z_Fatturato_Effettivo__c 
                        					- (mapOld.get(currFatt.Id).Z_Fatturato_Effettivo__c==null? 0 : mapOld.get(currFatt.Id).Z_Fatturato_Effettivo__c);
                        					
                        riga.Z_Fatt_Pot__c = (riga.Z_Fatt_Pot__c==null? 0: riga.Z_Fatt_Pot__c)  + (currFatt.Z_Fatt_Pot__c==null? 0: currFatt.Z_Fatt_Pot__c)
                        										-(mapOld.get(currFatt.Id).Z_Fatt_Pot__c==null? 0: mapOld.get(currFatt.Id).Z_Fatt_Pot__c);
                        
                    }
                }
                //12/10/2010:ABorsani:aggiunto blocco ELSE per gestione fatturato potenziale
                else
                	//	Condizioni verificate:
                	//	1) Flag NON confermato e che non ha subito variazioni rispetto in precedenza
                	//	2) Importo fatturato potenziale diverso da NULL e che NON sia stato variato
                	
                {	//system.debug('$$$ currFatt.Z_Confermato__c '+currFatt.Z_Confermato__c +' - modificato: '+Trigger.oldMap.get(currFatt.Id).Z_Confermato__c!=currFatt.Z_Confermato__c+
                	//' currFatt.Z_Fatt_Pot__c '+currFatt.Z_Fatt_Pot__c+ ' variato '+(Trigger.oldMap.get(currFatt.Id).Z_Fatt_Pot__c!=currFatt.Z_Fatt_Pot__c));
                	if(!currFatt.Z_Confermato__c &&
                	   currFatt.Z_Fatt_Pot__c!=null && mapOld.get(currFatt.Id).Z_Fatt_Pot__c!=currFatt.Z_Fatt_Pot__c)
                	{
                		
                		if(!upRighe.containsKey(currFatt.Z_Righe_MDN__c))
	                    {
	                        Z_Righe_MDN__c riga = righe.get(currFatt.Z_Righe_MDN__c);
	                        //system.debug('$$$ PRIMA temp.Z_Fatt_Pot__c '+temp.Z_Fatt_Pot__c+ ' - mapOld.get(currFatt.Id).Z_Fatt_Pot__c '+
	                        //			  mapOld.get(currFatt.Id).Z_Fatt_Pot__c+ ' currFatt.Z_Rec_Pot__c '+currFatt.Z_Fatt_Pot__c);
	                        riga.Z_Fatt_Pot__c = (riga.Z_Fatt_Pot__c==null?0:riga.Z_Fatt_Pot__c) + (currFatt.Z_Fatt_Pot__c -(mapOld.get(currFatt.Id).Z_Fatt_Pot__c ==null?0:mapOld.get(currFatt.Id).Z_Fatt_Pot__c));//currFatt.Z_Fatt_Pot__c;                  
	                        upRighe.put(riga.Id, riga);
	                        //system.debug('$$$ DOPO temp.Z_Fatt_Pot__c '+temp.Z_Fatt_Pot__c);
	                    }else
	                     {
	                     	//system.debug('$$$ PRIMA ESIST upRighe.get(currFatt.Z_Righe_MDN__c).Z_Fatt_Pot__c '+upRighe.get(currFatt.Z_Righe_MDN__c).Z_Fatt_Pot__c+ ' - mapOld.get(currFatt.Id).Z_Fatt_Pot__c '+
	                        //			  mapOld.get(currFatt.Id).Z_Rec_Pot__c+ ' currFatt.Z_Rec_Pot__c '+currFatt.Z_Rec_Pot__c);
	                     	upRighe.get(currFatt.Z_Righe_MDN__c).Z_Fatt_Pot__c += (currFatt.Z_Fatt_Pot__c -(mapOld.get(currFatt.Id).Z_Fatt_Pot__c ==null?0:mapOld.get(currFatt.Id).Z_Fatt_Pot__c));
	                     	//system.debug('$$$ DOPO ESIST upRighe.get(currFatt.Z_Righe_MDN__c).Z_Fatt_Pot__c '+upRighe.get(currFatt.Z_Righe_MDN__c).Z_Fatt_Pot__c);
	                     }
                	}
                }
            }
            
            VariabiliStatiche.runFatturatoPeriodico=true;
            Database.SaveResult[] results = Database.update(upRighe.values());
        }
    /*}catch(Exception e)
    {
        System.assert(false,SystemMessage.getErrorString('FatturatoPeriodico_BI_BU_Conferma',e));
    }*/
}