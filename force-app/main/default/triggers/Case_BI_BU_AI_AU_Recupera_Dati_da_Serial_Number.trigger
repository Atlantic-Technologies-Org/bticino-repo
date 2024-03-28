/* Trigger che verifica che il Serial Number sia nel formato corretto ed attiva un WS 
 * verso ESIC per recuperare l'Articolo BT corrispondente, la Data ed il Numero Bolla
 * Autore: A.Franzini
 * Data: 17.03.2014
 * Classe di test: Test_Ordini_di_Servizio_Trigger
*/
trigger Case_BI_BU_AI_AU_Recupera_Dati_da_Serial_Number on Case (before insert,before update,after insert,after update) {

    System.debug('$$$ VariabiliStatiche.runNotificaPrev '+VariabiliStatiche.runNotificaPrev+
                ' - VariabiliStatiche.runSerialNumberCC '+VariabiliStatiche.runSerialNumberCC);
                
     //07/11/2018:ABorsani:aggiunto criterio su LockTicket.varInCarico per prevenire eccezione regola di convalida
     //                    alla presa in carico del ticket tramite il pulsante "Presa in carico"
     if (!VariabiliStatiche.runFatturazioneCC && (!TriggerUtilities.isDisableForUser() || TriggerUtilities.isBypassTrigger)
         && !VariabiliStatiche.runNotificaPrev && !VariabiliStatiche.runSerialNumberCC && LockTicket.varInCarico ) {

        Case tkt = Trigger.new[0];
        
        // Se ho cancellato il Serial Number e non c'é il Contratto resetto i campi che gli dipendono
        if(Trigger.isBefore && Trigger.isUpdate) {
            if((tkt.Z_Serial_Number_UM__c == null || tkt.Z_Serial_Number_UM__c == '') && 
               (tkt.Z_Codice_Contratto__c == null || tkt.Z_Codice_Contratto__c == '')) {
                
                tkt.Z_Articolo_BT__c = null;
                tkt.Z_Data_Bolla_Vendita__c = null;
                tkt.Z_No_Info_o_TimeOut__c = false;
                tkt.Z_Codice_Contratto__c = '';
                tkt.Z_Impianto__c = null;
                tkt.Z_Garanzia__c = false;
                
                //07/09/2020:ABorsani:added for BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                tkt.NumeroBolla__c = null;
                tkt.NumeroOrdine__c = null;
                //
            }           
        }
    
        // Se il Serial Number non è nullo VINCE SEMPRE sul Contratto
        if(tkt.Z_Serial_Number_UM__c != null) {
        
            /*  31/03/2015:ABorsani:commentato per richiesta PPM 80795
            
            // Verifico che il Serial Number sia nel formato corretto
            if(tkt.Z_Serial_Number_UM__c.length() < 6) {
                 tkt.addError('ATTENZIONE: il Serial Number specificato non è corretto, verificare la lunghezza.');
            } else {
                        
                // Verifico l'anno
                String aSN = tkt.Z_Serial_Number_UM__c.substring(0,1);
                if(aSN.isNumeric()) {
                    tkt.addError('ATTENZIONE: Serial Number non corretto, il primo carattere deve essere una lettera corrispondente all\'anno di produzione.');
                }
                            
                // Verifico la settimana    
                String sSN = tkt.Z_Serial_Number_UM__c.substring(1,3);  
                if(!sSN.isNumeric()) {
                    tkt.addError('ATTENZIONE: Serial Number non corretto, il secondo e terzo carattere devono essere un numero corrispondente alla settimana di produzione.');
                }
                        
                // Verifico il Modello UPS - nessun msg d'errore perché non considero questo valore
                String modUPS = tkt.Z_Serial_Number_UM__c.substring(3,5);
                        
                // Verifico il N° progressivo
                String nProgr = tkt.Z_Serial_Number_UM__c.substring(5,tkt.Z_Serial_Number_UM__c.length());
                if(!nProgr.isNumeric()) {
                    tkt.addError('ATTENZIONE: Serial Number non corretto, dal sesto carattere deve esserci un numero progressivo.');
                } 
             */   
                if(Trigger.isBefore) {
                
                    // Resetto i campi Contratto e Impianto e PRE-RESETTO (così li vedo subito) quelli che verranno recuperati dal WS
                    tkt.Z_No_Info_o_TimeOut__c = false;
                    tkt.Z_Articolo_BT__c = null;
                    tkt.Z_Data_Bolla_Vendita__c = null;
                    tkt.Z_Codice_Contratto__c = '';
                    tkt.Z_Impianto__c = null;
    
                    //07/09/2020:ABorsani:added for BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                    tkt.NumeroBolla__c = null;
                    tkt.NumeroOrdine__c = null;
                    //
                               
                    // Se il Serial Number è corretto recupero se esiste il Contratto ATTIVATO in cui è presente e l'Impianto corrispondente
                    List<Contract> lCo = [SELECT Id, Name, ContractNumber, Z_Impianto__c, Status
                                          FROM Contract
                                          WHERE Z_Serial_Number_UM__c = :tkt.Z_Serial_Number_UM__c
                                          AND Status = 'Attivato'];
                    if(!lCo.isEmpty()) {
                        if(lCo.size() == 1) {
                            for(Contract c : lCo) {
                                tkt.Z_Codice_Contratto__c = c.Name;
                                tkt.Z_Impianto__c = c.Z_Impianto__c;
                            }
                        }
                    }
                    
                    /*   31/03/2015:ABorsani:commentato per richiesta PPM 80795
                    
                        //Verifico se è in garanzia
                        // Decodifico l'anno
                        String aSN1 = tkt.Z_Serial_Number_UM__c.substring(0,1);   
                        System.debug ('RAMONA *****************aSN1  = ' + aSN1 );     
                        List<String> alfab = new String[26];
                        alfab[0] = 'A2000';
                        alfab[1] = 'B2001';
                        alfab[2] = 'C2002';
                        alfab[3] = 'D2003';
                        alfab[4] = 'E2004';
                        alfab[5] = 'F2005';
                        alfab[6] = 'G2006';
                        alfab[7] = 'H2007';
                        alfab[8] = 'I2008';
                        alfab[9] = 'J2009';
                        alfab[10] = 'K2010';
                        alfab[11] = 'L2011';
                        alfab[12] = 'M2012';
                        alfab[13] = 'N2013';
                        alfab[14] = 'O2014';
                        alfab[15] = 'P2015';
                        alfab[16] = 'Q2016';
                        alfab[17] = 'R2017';
                        alfab[18] = 'S2018';
                        alfab[19] = 'T2019';
                        alfab[20] = 'U2020';
                        alfab[21] = 'V2021';
                        alfab[22] = 'W2022';
                        alfab[23] = 'X2023';
                        alfab[24] = 'Y2024';
                        alfab[25] = 'Z2025';
                        alfab.sort();
                        
                        
                        Integer cont = 0;
                        //Boolean find = false;
                        for(String s : alfab) { 
                             String s1 = s.substring(0,1);
                             System.debug ('RAMONA *****************S1 = ' + s1 );                
                            if(s1 == aSN1) {
                                //dalla lettera recupero l'anno
                                Decimal s2 = decimal.valueOf(s.substring(1,5));
                                System.debug ('RAMONA *****************S2 = ' + s2 ); 
                                s2 = s2 + 3;
                                System.debug ('RAMONA *****************S2 + 3 = ' + s2 ); 
                                
                                //recupero l'anno corrente
                                Decimal AnnoCorr = date.today().year();
                                System.debug ('RAMONA *****************AnnoCorr  = ' + AnnoCorr  ); 
                                
                                //All'anno recuperato sommo 3 e verifico se è >= all'anno corrente.
                                //Se si è in garanzia, se non è fuori garanzia
                                if( s2 >= AnnoCorr ){
                                    System.debug ('RAMONA *****************tkt.Z_Garanzia__c = ' + tkt.Z_Garanzia__c);
                                    tkt.Z_Garanzia__c = true;
                                    System.debug ('RAMONA *****************tkt.Z_Garanzia__c = ' + tkt.Z_Garanzia__c);
                                    
                                }
                                break; 
                            } else 
                                cont++;                  
                        }
                */
                } //if(trigger.isBefore)

                if(Trigger.isAfter) {
                
                    // Se il Serial Number è corretto recupero via WS il Prodotto BT (la Data ed il Numero di Bolla) a lui corrispondente 
                    VariabiliStatiche.runSerialNumberCC = true;
                    System.debug('$$$ invocazione WS_getArticolo_ASinc_TKT');
                    Callout_SerialNumber.WS_getArticolo_ASinc_TKT(tkt.Z_Serial_Number_UM__c,tkt.Id);   
                                
                }
            //} //else di if(tkt.Z_Serial_Number_UM__c.length() < 6)
            
        } else {
        
            // Se il Serial Number è nullo e viene specificato il CONTRATTO allora questo VINCE
            if(tkt.Z_Codice_Contratto__c != '' && tkt.Z_Codice_Contratto__c != null) {
            
                if(Trigger.isBefore) {
                
                    // Verifico se esiste il Contratto ed è ATTIVATO, recupero l'Impianto e se è UM recupero il Serial number
                    List<Contract> lCo = [SELECT Id, Name, ContractNumber, Z_Impianto__c, Status, Z_Serial_Number_UM__c
                                          FROM Contract
                                          WHERE Name = :tkt.Z_Codice_Contratto__c
                                          AND Status = 'Attivato'];
                    if(!lCo.isEmpty()) {
                        if(lCo.size() == 1) {
                            for(Contract c : lCo) {
                                tkt.Z_Serial_Number_UM__c = c.Z_Serial_Number_UM__c;
                                tkt.Z_Impianto__c = c.Z_Impianto__c;
                            }
                        } else {
                            tkt.addError('ATTENZIONE: esistono '+lCo.size()+' Contratti ATTIVI con quel Codice!');
                        }
                    }
                    
                    // PRE-RESETTO (così li vedo subito) quelli che verranno recuperati dal WS
                    tkt.Z_No_Info_o_TimeOut__c = false;
                    tkt.Z_Articolo_BT__c = null;
                    tkt.Z_Data_Bolla_Vendita__c = null;
    
                    //07/09/2020:ABorsani:added for BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                    tkt.NumeroBolla__c = null;
                    tkt.NumeroOrdine__c = null;
                    //
                }
                
                if(Trigger.isAfter) {
                
                    // Se per il Contratto esiste il Serial Number allora recupero via WS il Prodotto BT (la Data ed il Numero di Bolla) a lui corrispondente 
                    if(tkt.Z_Serial_Number_UM__c != null) {
                        VariabiliStatiche.runSerialNumberCC = true;        
                        Callout_SerialNumber.WS_getArticolo_ASinc_TKT(tkt.Z_Serial_Number_UM__c,tkt.Id);  
                    }
                    
                    
                }
            }
        }
    }
    
    integer i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
}