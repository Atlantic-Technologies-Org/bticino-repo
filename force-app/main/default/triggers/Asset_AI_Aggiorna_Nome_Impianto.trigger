/* Trigger che in creazione inserisce il NOME IMPIANTO nella forma 'Impianto' + Codice Impianto */
trigger Asset_AI_Aggiorna_Nome_Impianto on Asset (after insert) {

    List<Asset> la = new List<Asset>();

    for(Asset a : Trigger.New) {
        if(a.Name == null || a.Name == 'Impianto xxx') {
            Asset tempAsset = new Asset(id=a.Id,Name='Impianto '+a.Z_Cod_Impianto__c);
            la.add(tempAsset); 
        }
    }

    if(!la.isEmpty())
        update la;
}