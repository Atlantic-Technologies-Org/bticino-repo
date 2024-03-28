/**
*	Autore:			Mauro Vitamia
*	Data creazione: 24/11/2017
*	Descrizione:	Carica da csv i prodotti con formato [Codice Quantità] quando la richiesta reso è in stato 'Aperta'
*   Classe di Test: Test_CaricaRigheReso
**/
global virtual with sharing class CaricaRigheReso {

    //Variabili generali
    public Blob csvFileBody							{get;set;}
    public string csvAsString						{get;set;}

    //Variabili Array csvFileLines
    public String[] csvFileLines					{get;set;}
    private decimal quantita;

    //Variabili gestione avvisi
    public boolean preview							{get;set;}
    public boolean someRowFailed					{get;set;}
    public boolean alert							{get;set;}
    public boolean success							{get;set;}
    public String message							{get;set;}

    //public String richiestaResoId					{get;set;}
    public String resoId							{get;set;}
    public List<Z_RigaRichiestaReso__c> resoList	{get;set;}
    public List<wrapper> righeResoList				{get;set;}
    public List<wrapper> righeResoErroriList		{get;set;}

    //SLantini::BICSWT-973 Impedire il caricamento di un file se lo stato è Approvato/Inviato
    public boolean importButtonVisible  			{get;set;}
    public Z_RichiestaReso__c resoRecord;
    //

    public CaricaRigheReso(ApexPages.StandardController stdController){
        resoId = Apexpages.currentPage().getParameters().get('id');
        resoList = New List<Z_RigaRichiestaReso__c>();
        csvFileLines = New String[]{};
        righeResoList = New List<wrapper>();
        righeResoErroriList = New List<wrapper>();
        alert = false;
        success = false;
        preview = false;

        //SLantini::BICSWT-973 Impedire il caricamento di un file se lo stato è Approvato/Inviato
        importButtonVisible = false;
        try{
            resoRecord = [select Z_Stato__c from Z_RichiestaReso__c where id =: resoId and Z_Stato__c IN ('Approvata','Inviata') limit 1];
            importButtonVisible = resoRecord == null ? false : true;
            System.debug(importButtonVisible+' '+resoRecord);
        }catch(Exception e){

        }
        //

    }

    public void importCSVFile(){

        try{
            resoRecord = [select Z_Stato__c from Z_RichiestaReso__c where id =: resoId and Z_Stato__c NOT IN ('Approvata','Inviata') limit 1];
        }catch(Exception e){
            alert = true;
            success = false;
            message = Label.RichiestaResoImportFile_Errore;
            return;
        }

        system.debug('Tipo Elemento ' + csvFileBody);
        system.debug('Nome Elemento ' + csvAsString);

        //Set ExternalId prodotto
        Set<String> productsExtIds = New Set<String>();

        //Mappa [Id Prodotto, Oggetto]
        Map<String,product2> productsMapbyExtId = New Map<String,product2>();

        try{
            //Converto il file in una stringa
            csvAsString = csvFileBody.toString();
            system.debug('Stringa file + csvFileBody ' + csvAsString);

            //Divido la stringa in righe
            csvFileLines = csvAsString.split('\n');
            system.debug('Array csvFileLines dopo Split ' + csvFileLines);

            for(string line: CSVFileLines){
                //Array [Codice, Quantità]
                string[] csvRecordDataSplit = line.split(';');
                String ExtId = csvRecordDataSplit[0];

                //Verifico L'ExtId nel Set productsExtIds evitando righe duplicate //TODO come dovrebbe funzionare?
                if(!productsExtIds.contains(ExtId)){
                    productsExtIds.add(ExtId);
                }
            }

        }catch (Exception a){
            system.debug('errore ' + a);
            alert = true;
            success = false;
            message = 'Errore durante l\'import del file, verificare che il formato del file csv sia corretto';
            return;
        }

        try{
            //Creo Lista di tutti prodotti con ExtId presente nel Set productsExtIds che abbiano RecordType 'Articolo'
            List<Product2> allProducts = [Select Id, Name, ProductCode from product2 where ProductCode IN: productsExtIds and recordtype.name = 'Articolo'];

            //Popolo la mappa con Id Prodotto e Oggetto Prodotto
            for(Product2 prod: allProducts){
                if(!productsMapbyExtId.keyset().contains(prod.ProductCode)){
                    productsMapbyExtId.put(prod.ProductCode, prod);
                }else{
                    system.debug('Errore Mappa non contiene codice prodotto ' + productsMapbyExtId.keyset());
                    system.debug('prod.ProductCode ' + prod.ProductCode);
                	system.debug('prod.Id ' + prod.Id);
                }
            }

            //Su base Id mappa productsMapbyExtId, istanzio oggetto, assegno quantità faccio insert
            for(string line: CSVFileLines){
                string[] csvRecordDataSplit = line.split(';');
                String ExtId = csvRecordDataSplit[0];
                quantita = decimal.valueOf(csvRecordDataSplit[1].trim());

                Z_RigaRichiestaReso__c rigaReso = new Z_RigaRichiestaReso__c();
                rigaReso.Z_Quantita__c = quantita;

                if(productsMapbyExtId.keySet().contains(ExtId)){
                    rigaReso.Z_Prodotto__c = productsMapbyExtId.get(ExtId).Id;
                    rigaReso.Z_RichiestaReso__c = resoId;
                    resoList.add(rigaReso);

                    wrapper wrap = new wrapper(rigaReso, ExtId, productsMapbyExtId.get(ExtId).Name);
                    righeResoList.add(wrap);
                }
                else{
                    righeResoErroriList.add(new wrapper(rigaReso, ExtId, 'Nessun prodotto corrisponde al codice fornito'));
                    someRowFailed = true;
                }
            }

            if(!resoList.isEmpty()){
              List<Z_RigaRichiestaReso__c> righeToDelete = [SELECT Id FROM Z_RigaRichiestaReso__c WHERE Z_RichiestaReso__c = :resoId];
              if(righeToDelete.size()>0)
                delete righeToDelete;

            	insert resoList;
              preview = true;
            }

            if(preview){
                success = true;
                alert = false;
                //message = 'Operazione riuscita';
            }
        }
        catch (Exception e)
        {
            system.debug('errore ' + e);
            alert = true;
            success = false;
            message = 'Errore durante l\'import del file, verificare che il file sia .Csv delimitato da virgole, [Codice Quantità] - Es. XXXX 3';
            return;
        }
    }

    public class wrapper{
        public Z_RigaRichiestaReso__c rigaReso { get;set; }
        public String prodCode { get;set; }
        public String prodName { get;set; }

        public wrapper(Z_RigaRichiestaReso__c rigaReso, String prodCode, String prodName){
            this.rigaReso = rigaReso;
            this.prodCode = prodCode;
            this.prodName = prodName;
        }
    }
}