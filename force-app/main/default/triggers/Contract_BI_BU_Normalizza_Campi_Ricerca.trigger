/* Trigger che normalizza i campi NAME e SERIAL NUMBER per la ricerca
*/
trigger Contract_BI_BU_Normalizza_Campi_Ricerca on Contract (before insert,before update) {

    Contract c = Trigger.New[0];
    
    // Se sono in inserimento del contratto oppure se sto modificando uno di quei 2 campi
    if (Trigger.isInsert || c.Name != Trigger.Old[0].Name || c.Z_Serial_Number_UM__c != Trigger.Old[0].Z_Serial_Number_UM__c) {
        c.Z_Codice_Contratto_Normalizzato__c = Normalization.BasicNormalize(c.Name);
        c.Z_Serial_Number_Normalizzato__c = Normalization.BasicNormalize(c.Z_Serial_Number_UM__c);
    }
}