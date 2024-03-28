// Commento per Aggiornamento Utenza
trigger BCF_BI_BU_Dividi_IBAN on Z_Banca_Cliente_Fatturabile__c (before insert,before update)
{
    try
    {
        Z_Banca_Cliente_Fatturabile__c conto = Trigger.new[0];
        
        String IBAN = conto.Z_IBAN__c;
        IF(IBAN != null && IBAN != ''){//10/05/2022 SLantini modificato dopo l'inserimento del campo SWIFT per le banche estere
            conto.Z_Codice_Paese__c = IBAN.substring(0,2);
            conto.Z_CIN__c = IBAN.substring(4,5);
            conto.Z_ABI__c = IBAN.substring(5,10);
            conto.Z_CAB__c = IBAN.substring(10,15);
            conto.Z_Numero_Conto__c = IBAN.substring(15,IBAN.length());
        }

    }
    catch(Exception e)
    {
        Trigger.new[0].addError('Verifica il formato dell\'IBAN inserito (esempio: IT12L1234512345123456789012)');
    }
}