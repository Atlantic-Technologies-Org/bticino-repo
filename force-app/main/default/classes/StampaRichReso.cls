/**
*	Autore:			Mauro Vitamia
*	Data creazione: 17/11/2017
*	Descrizione:	Stampa in formato PDF una richiesta di reso
*   Classe di Test: Test_StampaRichReso
**/
global virtual with sharing class StampaRichReso {

		  public String isPDF 			 {get; set;}
    //Variabili Base
	private id resoId;
    public Z_RichiestaReso__c richiestaReso  {get; set;}
    public boolean ritiroCliente 			 {get; set;}

    //Variabili Date
    public String dateToday 				 {get; set;}
    public String dateApproval 				 {get; set;}
    public String dataRitiro 				 {get; set;}
    public String dataBolla 				 {get; set;}
    private String magazzino;

    //Custom Metadata Type
    public Sede_Magazzino__mdt sedeMagazzino {get; set;}

    public StampaRichReso(ApexPages.StandardController stdCtrl){
		//resoId = Apexpages.currentPage().getParameters().get('id'); MODIFICARE ID
		resoId = stdCtrl.getId();
		init();
    }

    public void init(){
			isPdf = isPdf();
    	if(!String.isEmpty(resoId)){
	    	richiestaReso = [SELECT id,
									Name,
									Z_Stato__c,
									Z_RegionTitolare__c,
									Z_RegionalManager__r.Name,
									toLabel(Z_Causale__c),
									Z_Magazzino__c,
									Z_CodiceCliente__c,
									Z_IndirizzoCliente__c,
									Z_CodiceDestinazione__c,
									Z_Nominativo__r.Name,
									Z_RiferimentoCliente__c,
									Z_TelefonoNominativo__c,
									Z_FaxCliente__c,
									Z_DataRitiro__c,
									Z_Note__c,
									Z_ImportoLordo__c,
									Z_Abbattimento__c,
									Z_BollaCliente__c,
									Z_DataBolla__c,
									Z_Cliente__r.Name,
									Z_DataApprovazione__c,
									Z_RitiroCliente__c,
									Z_RagSocialeRitiroMerce__c,
									Z_Via__c,
									Z_CAP__c,
									Z_Localita__c,
									Z_Provincia__c,
									Z_Fax__c,
									Z_TelefonoNoRitiro__c,
									Z_TipoReso__c
									FROM Z_RichiestaReso__c
									WHERE id =: resoId];

			magazzino = richiestaReso.Z_Magazzino__c;

			if(!String.isEmpty(magazzino)){
				sedeMagazzino = [SELECT Label,
										Z_Sede__c,
										Z_Indirizzo__c,
										Z_Cap__c,
										Z_Localita__c,
										Z_Provincia__c,
										Z_Nazione__c
										FROM Sede_Magazzino__mdt
										WHERE Label =: magazzino];
			}


			ritiroCliente = richiestaReso.Z_RitiroCliente__c;
			if(richiestaReso.Z_DataApprovazione__c != null){
				dateApproval = richiestaReso.Z_DataApprovazione__c.day() + '/' + richiestaReso.Z_DataApprovazione__c.month() + '/' + richiestaReso.Z_DataApprovazione__c.year();
			}

			if(richiestaReso.Z_DataRitiro__c != null){
				dataRitiro = richiestaReso.Z_DataRitiro__c.day() + '/' + richiestaReso.Z_DataRitiro__c.month() + '/' + richiestaReso.Z_DataRitiro__c.year();
			}

			if(richiestaReso.Z_DataBolla__c != null){
				dataBolla = richiestaReso.Z_DataBolla__c.day() + '/' + richiestaReso.Z_DataBolla__c.month() + '/' + richiestaReso.Z_DataBolla__c.year();
			}

			dateToday = Date.today().day() + '-' + Date.today().month() + '-' + Date.today().year();
		}
    }

		public String isPdf() {
			if (ApexPages.currentPage().getParameters().get('notPdf') == 'true')
				return null;
			else
				return 'PDF';
			}
}