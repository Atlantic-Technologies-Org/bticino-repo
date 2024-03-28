public class ClonaProgetto
{
    
    public Z_Progetto__c        prog_Orig;
    public Boolean              viewLink{get; set;}
    
    public ClonaProgetto(ApexPages.StandardController stdController)
    {
        //Recupero dal progetto originale le informazioni che voglio avere nel progetto clonato
        prog_Orig = [Select z.Id, 
                            z.Name, 
                            z.OwnerId, 
                            z.Z_Verifica_ID_Bando__c, 
                            z.Z_Accettato__c, 
                            z.Z_Accordo_S_Tecnico__c, 
                            z.Z_Account__c, 
                            z.Z_Apertura_Effettiva_del_Progetto__c,
                            z.Z_CAP__c,
                            z.Z_Categoria_Lavoro__c, 
                            z.Z_Citt_Cliente__c,
                            z.Z_citta__c,
                            z.Z_Completamento_Lavoro__c,
                            z.Z_Fonte_Opportunita__c,
                            z.Z_ID_Cliente__c,
                            z.Z_ID_Opportunit__c,
                            z.Z_Indirizzo__c,
                            z.Z_Mercato__c, 
                            z.Z_Nazione__c,
                            z.Z_Nome_Bando__c,
                            z.Z_Numero_Unit__c,
                            z.Z_Potenziale_IE__c,
                            z.Z_Progetto_Originale__c,
                            z.Z_Provincia__c,
                            z.Z_Provincia_Cliente__c,
                            z.Z_Region_Cliente__c,
                            z.Z_RegionCompetenza__c,
                            z.Z_Segnalato_da__c,
                            z.Z_Settore_di_Mercato__c, 
                            z.Z_Tipo_di_Opportunita__c,
                            z.Z_Tipo_Lavoro__c
                       From Z_Progetto__c z
                      Where Z_Progetto__c.Id = :ApexPages.currentPage().getParameters().get('id')];
        viewLink = false;
    }
    
    public PageReference clonazione()
    {  
        PageReference page = null;
        
        Database.error err1;
        Z_Progetto__c prog_Clone = new Z_Progetto__c();
        
        try 
        {    
            
          if ( prog_Orig.Z_Tipo_di_Opportunita__c == cost.TIPO_PROGETTO_LAVORO || prog_Orig.Z_Tipo_di_Opportunita__c == cost.TIPO_PROGETTO_GRANDE_LAVORO )
          {
            prog_Clone = prog_Orig.clone(false,false);
            
            //AlbertoF - 03.04.2012: Forzo Accordo Commerciale per annullare il valore di default
            if(prog_Orig.Z_Accordo_S_Tecnico__c == null) prog_Clone.Z_Accordo_S_Tecnico__c = null;
            
            //Imposto lo stato del campo 'Stato di progettazione' con il valore 'In Progettazione'
            prog_Clone.Z_Stato_dell_Opportunit__c = Cost.PROGETTO_STATO_IN_PROGETTAZIONE;
            
            //Imposto lo stato del campo 'Stato di progettazione' con il valore 'In Progettazione'
            prog_Clone.Name = 'Clone di '+ prog_Orig.Z_ID_Opportunit__c + ' ( ' + System.now()+ ' )';
            
            //Imposto nel progetto clonato l'ID del progetto di origine
            prog_Clone.Z_Progetto_orig__c = prog_Orig.Z_ID_Opportunit__c;
            
            //Imposto la data di apertura effettiva con la data della clonazione.
            prog_Clone.Z_Apertura_Effettiva_del_Progetto__c = system.today();
                        
            // *** Imposto la var. statica a FALSE prima di fare la INSERT per bloccare alcuni trigger ***
            VariabiliStatiche.runClonazioneProgetto = false;   
             
            Database.SaveResult result1 = Database.insert(prog_Clone,false);
           
            if(result1.isSuccess())
            {            
                //clono gli elenchi correlati
                //Team Azione
                List<Z_Team_Azione__c> TeamAzione_Clone = new List<Z_Team_Azione__c>();
                List<Z_Team_Azione__c> listRighe = new List<Z_Team_Azione__c>();
                List<Z_Team_Azione__c> listRighe_Clone = new List<Z_Team_Azione__c>();
                 
                listRighe = [Select ta.ID_Venditore_Associato_2__c, 
                                    ta.Name, ta.Z_Azione__c, ta.Z_Progetto__c, 
                                    ta.Z_Ruolo_Venditore__c, ta.Z_Scadenza__c, ta.Z_Utente__c 
                            From Z_Team_Azione__c ta 
                            where ta.Z_Progetto__c = :prog_Orig.Id];
     
                Integer i = 0;
                for(Z_Team_Azione__c riga : listRighe)
                  {   
                      listRighe_Clone.add(riga.Clone(false, false));
                      listRighe_Clone.get(i).Z_Progetto__c = prog_Clone.Id;
                      i++;
                  }  
                  Database.SaveResult[] result2 = Database.insert(listRighe_Clone,false);
                  
                 //Controllo errori durante la clonazione
                 List<Database.Error> err2 = new List<Database.Error>();
    
                  for(Database.SaveResult sr:result2)
                      if(!sr.isSuccess())
                          err2.add(sr.getErrors()[0]);
                  
                 if(err2==null || err2.size()==0)
                  {              
                    //Clienti Coinvolti
                    List<Z_Clienti_Coinvolti__c> ClientiCoinvolti_Clone = new List<Z_Clienti_Coinvolti__c>();
                    List<Z_Clienti_Coinvolti__c> listRigheCliCoin = new List<Z_Clienti_Coinvolti__c>();
                    List<Z_Clienti_Coinvolti__c> listRigheCliCoin_Clone = new List<Z_Clienti_Coinvolti__c>();
                    
                    // Roberto 07/04/2017 per dismissione campo referente e mansione contatto
                    // listRigheCliCoin = [Select z.Z_Account__c, z.Z_Mansione_Contatto__c, z.Z_Referente__c, 
                    //                           z.Z_Region__c, z.Z_Ruolo_Cliente__c, 
                    //                           z.Z_Utente__c, z.Z_Progetto__c
                    //                    from Z_Clienti_Coinvolti__c z
                    //                    where z.Z_Progetto__c = :prog_Orig.Id];      
                    
					listRigheCliCoin = [Select z.Z_Account__c, 
                                               z.Z_Region__c, z.Z_Ruolo_Cliente__c, 
                                               z.Z_Utente__c, z.Z_Progetto__c
                                        from Z_Clienti_Coinvolti__c z
                                        where z.Z_Progetto__c = :prog_Orig.Id];                                               
         
                    i = 0;
                    for(Z_Clienti_Coinvolti__c rigaCliCoin : listRigheCliCoin)
                      {   
                          if(rigaCliCoin.Z_Ruolo_Cliente__c == Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO) rigaCliCoin.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_GARA;
                          listRigheCliCoin_Clone.add(rigaCliCoin.Clone(false, false));
                          listRigheCliCoin_Clone.get(i).Z_Progetto__c = prog_Clone.Id;
                          i++;
                      }  
                    Database.SaveResult[] result3 = Database.insert(listRigheCliCoin_Clone,false);
                    
                    //Controllo errori durante la clonazione
                     List<Database.Error> err3 = new List<Database.Error>();
        
                     for(Database.SaveResult sr:result3)
                          if(!sr.isSuccess())
                              err3.add(sr.getErrors()[0]);                  
                    if(err3==null || err3.size()==0)
                      {
                          ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, 'Clonazione avvenuta correttamente.'));
                          page = new PageReference('/'+prog_Clone.Id+'/e?retURL=%2F'+prog_Clone.Id);
                          page.setRedirect(true);
                      }else
                      {
                          delete(prog_Clone);
                          ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, ('Errore durante la clonazione dei Clienti Coinvolti:'+SystemMessage.getWellFormedMessage(err3.get(0)))));
                      }
                      
                      
                     }
                     //else err2 
                     else
                     {
                      delete(prog_Clone);
                      ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, ('Errore durante la clonazione del Team Azione:'+SystemMessage.getWellFormedMessage(err2.get(0)))));
                     }      
           }else
            {   
             ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, ('Progetto Originale Incompleto, controllare i dati. Errore durante il salvataggio del progetto: '+ SystemMessage.getWellFormedMessage(result1.getErrors()[0]))));
            }
            }
            else
            {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, ('Si possono clonare progetti con Stato Opportunità uguale a LAVORO o GRANDE LAVORO')));
            }
        }catch(System.DMLException e)
        {
            if(prog_Clone!=null && prog_Clone.Id!=null)
              delete(prog_Clone);
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, SystemMessage.getWellFormedMessage(e)));
        }
        catch(System.Exception e)
        {
            if(prog_Clone!=null && prog_Clone.Id!=null)
                delete(prog_Clone);
            SystemMessage.controllerError('ClonaProgetto', e);
        }
        viewLink = true;
        return page;
        
        
    }
    
    public PageReference backProgetto()
    {
        PageReference page = new PageReference('/'+prog_Orig.Id);
        page.setRedirect(true);
        return page;
    }


}