/**
*   Autore:         Andrea Borsani
*   Data creazione: 03/09/2018
*   Descrizione:    Contiene le logiche del trigger 
*
**/
public class SogliaApprovazione_Handler {
    
    public static void checkDuplicati(List<Z_Soglia_Approvazione__c> listNew, Map<Id, Z_Soglia_Approvazione__c> mapOld){
        
        //ABorsani: 08/10/2010: aggiunto alla chiave il campo Z_Ruolo_Rich__c
        //09/09/2018:ABorsani: aggiunto campo Z_UtenteRich__c per CRM-1077: Modifica della configurazione delle soglie di approvazione trattative
        for(Z_Soglia_Approvazione__c soglia: listNew){
        
            soglia.Z_Id_Esterno__c=soglia.Z_MDN__c+ soglia.Z_Id_Ruolo__c+ soglia.Z_Utente_MKO__c+
                                    soglia.Z_Id_Ruolo_Rich__c+ soglia.Z_UtenteRich__c;
                                    
            system.debug('### SogliaApprovazione_Handler:checkDuplicati soglia.Z_Id_Esterno__c '+soglia.Z_Id_Esterno__c);
        }
    }
    
}