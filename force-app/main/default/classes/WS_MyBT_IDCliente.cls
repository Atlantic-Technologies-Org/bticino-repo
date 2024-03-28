/**
*   Autore:         Ramona Tocchella
*   Data creazione: 06/12/2016
*   Descrizione:    Restituisce al portale MyBticino l'ID del contatto
*                   presente nel ticket passato in input dal portale MyBticino
*   Classe di Test: Test_WS_MyBT_IDCliente            
**/

global class WS_MyBT_IDCliente {

    webservice static List<Ticket> SearchAnag(List<String> listRecId){
        
        List<Ticket> listTkt = new List<Ticket>();
        
        try{
            
            //Controllo che la lista non sia vuota
            if(listRecId==null || listRecId.isEmpty()){
                
                system.debug('************** if(listRecId==null || listRecId.isEmpty()){');
                
                //Messaggio di errore               
                Ticket ag = new Ticket();
                setError(ag,'-1','Nessun dato di input');
                listTkt.add(ag);
                
            }else{
                
                system.debug('************** sono in else ');
                Set<String> setTktId = new Set<String>(listRecId);
                
                //sObject sObj;

                    
                List<Case> listTkt1 = [select ContactId, caseNumber   
                                        from Case
                                        where caseNumber in :listRecId];
                    
                 system.debug('************** listTkt1 ' + listTkt1);   
                 
                 If (!listTkt1.isEmpty()){
                 
                 //Salvataggio in struttura dati da restituire
                 for(Case tkt: listTkt1){
                    
                 	Ticket ag = new Ticket();
                    
                  	system.debug('************** dentro il for ');   
                    
                    ag.recId  = tkt.Id;
                    ag.ID_CON = tkt.ContactId;
                    ag.Code_error = '0';
                    ag.Desc_error = 'Ticket/Contatto Trovato';
                    
                    system.debug('************** ag.recId ' + ag.recId);   
                    system.debug('************** ag.ID_CON' + ag.ID_CON);   
                 
                    listTkt.add(ag);
                    setTktId.remove(tkt.CaseNumber);
                }
                    
                //Verifico la presenza di record non più esistenti/cancellati
                detectMissingRecords(listTkt, setTktId);
              }
              else{
              		//Messaggio di errore               
                Ticket ag = new Ticket();
                setError(ag,'-1','Nessun dato di input');
                listTkt.add(ag);
              }
            } //else 
            
        
        }catch(Exception e){
            
            listTkt.clear();
            Ticket ag = new Ticket();
            setError(ag,'-1','Errore '+e.getMessage());
            listTkt.add(ag);
        }
        
        return listTkt;
    }
    
    

    
  
    static void detectMissingRecords(List<Ticket> listTkt, Set<String> setRecId){
        
        system.debug('$$$ setRecId '+setRecId);
        for(String recId: setRecId){
                        
            Ticket ag = new Ticket();
            setError(ag,'1',Cost.WS_Rec_Not_Found);
            ag.recId = recId;
            listTkt.add(ag);
        }
        
    }
    
    static void setError(Ticket ag, String code, String descr){
        ag.RecId=null;
        ag.ID_CON=null;
        ag.Code_error = code;
        ag.Desc_error = descr;
    }
    
    global class Ticket{

        webservice String   Code_error;
        webservice String   Desc_error;
        webservice String   RecId;

        webservice String ID_CON;
        
    }
}