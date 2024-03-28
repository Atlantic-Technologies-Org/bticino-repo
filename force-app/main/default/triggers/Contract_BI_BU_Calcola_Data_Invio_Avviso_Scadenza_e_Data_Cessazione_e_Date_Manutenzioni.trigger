/*
 * Trigger che aggiorna la data Z_Data_Invio_Avviso_Scadenza__c non visibile che serve per gestire
 * l'invio di una mail di avviso scadenza
 */
trigger Contract_BI_BU_Calcola_Data_Invio_Avviso_Scadenza_e_Data_Cessazione_e_Date_Manutenzioni on Contract (before insert,before update) {

    if ( TriggerUtilities.isDisableForUser() == false ) {
     
         Contract c = Trigger.New[0];
         
         // Calcolo Data Avviso Scadenza
         if(c.Z_Data_Scadenza__c != null && c.Z_Intervallo_di_Allert__c != null) {
             if(c.Z_Intervallo_di_Allert__c == '15 giorni')
                 c.Z_Data_Invio_Avviso_Scadenza__c = c.Z_Data_Scadenza__c.addDays(-15);                 
             if(c.Z_Intervallo_di_Allert__c == '30 giorni')
                 c.Z_Data_Invio_Avviso_Scadenza__c = c.Z_Data_Scadenza__c.addDays(-30);                 
             if(c.Z_Intervallo_di_Allert__c == '45 giorni')
                 c.Z_Data_Invio_Avviso_Scadenza__c = c.Z_Data_Scadenza__c.addDays(-45);                 
             if(c.Z_Intervallo_di_Allert__c == '60 giorni')
                 c.Z_Data_Invio_Avviso_Scadenza__c = c.Z_Data_Scadenza__c.addDays(-60);                 
             if(c.Z_Intervallo_di_Allert__c == '75 giorni')
                 c.Z_Data_Invio_Avviso_Scadenza__c = c.Z_Data_Scadenza__c.addDays(-75);                 
             if(c.Z_Intervallo_di_Allert__c == '90 giorni')
                 c.Z_Data_Invio_Avviso_Scadenza__c = c.Z_Data_Scadenza__c.addDays(-90);                 
         }
         
         // Calcolo Data Avviso Prima e Seconda Manutenzione
         if(c.Z_Data_Prima_Manutenzione__c != null && c.Z_Alert_prima_Manutenzione__c != null) {
             if(c.Z_Alert_prima_Manutenzione__c == '15 giorni')
                 c.Z_Data_Invio_Avviso_Prima_Manutenzione__c = c.Z_Data_Prima_Manutenzione__c.addDays(-15);                 
             if(c.Z_Alert_prima_Manutenzione__c == '30 giorni')
                 c.Z_Data_Invio_Avviso_Prima_Manutenzione__c = c.Z_Data_Prima_Manutenzione__c.addDays(-30);                 
             if(c.Z_Alert_prima_Manutenzione__c == '45 giorni')
                 c.Z_Data_Invio_Avviso_Prima_Manutenzione__c = c.Z_Data_Prima_Manutenzione__c.addDays(-45);                 
             if(c.Z_Alert_prima_Manutenzione__c == '60 giorni')
                 c.Z_Data_Invio_Avviso_Prima_Manutenzione__c = c.Z_Data_Prima_Manutenzione__c.addDays(-60);                 
             if(c.Z_Alert_prima_Manutenzione__c == '75 giorni')
                 c.Z_Data_Invio_Avviso_Prima_Manutenzione__c = c.Z_Data_Prima_Manutenzione__c.addDays(-75);                 
             if(c.Z_Alert_prima_Manutenzione__c == '90 giorni')
                 c.Z_Data_Invio_Avviso_Prima_Manutenzione__c = c.Z_Data_Prima_Manutenzione__c.addDays(-90);                 
         }
         if(c.Z_Data_Seconda_Manutenzione__c != null && c.Z_Alert_Seconda_Manutenzione__c != null) {
             if(c.Z_Alert_Seconda_Manutenzione__c == '15 giorni')
                 c.Z_Data_Invio_Avviso_Seconda_Manutenzione__c = c.Z_Data_Seconda_Manutenzione__c.addDays(-15);                 
             if(c.Z_Alert_Seconda_Manutenzione__c == '30 giorni')
                 c.Z_Data_Invio_Avviso_Seconda_Manutenzione__c = c.Z_Data_Seconda_Manutenzione__c.addDays(-30);                 
             if(c.Z_Alert_Seconda_Manutenzione__c == '45 giorni')
                 c.Z_Data_Invio_Avviso_Seconda_Manutenzione__c = c.Z_Data_Seconda_Manutenzione__c.addDays(-45);                 
             if(c.Z_Alert_Seconda_Manutenzione__c == '60 giorni')
                 c.Z_Data_Invio_Avviso_Seconda_Manutenzione__c = c.Z_Data_Seconda_Manutenzione__c.addDays(-60);                 
             if(c.Z_Alert_Seconda_Manutenzione__c == '75 giorni')
                 c.Z_Data_Invio_Avviso_Seconda_Manutenzione__c = c.Z_Data_Seconda_Manutenzione__c.addDays(-75);                 
             if(c.Z_Alert_Seconda_Manutenzione__c == '90 giorni')
                 c.Z_Data_Invio_Avviso_Seconda_Manutenzione__c = c.Z_Data_Seconda_Manutenzione__c.addDays(-90);                 
         }
         
         // Se sto cessando un contratto metto la data di cessazione uguale ad oggi
         if(trigger.isUpdate) {
         
             Contract c_Old = Trigger.Old[0];
             
             if(c.Status == 'Cessato' && c.Status != c_Old.Status)
                 c.Z_Data_Cessazione__c = date.today();
         }
    }
}