public with sharing class BS_PrezzoNettoController {

	public class ProductWr{
		@auraEnabled
		public String idProdotto{get;set;}
		@auraEnabled
		public String codiceProdotto{get;set;}
		@auraEnabled
		public Integer qtyProdotto{get;set;}
		@auraEnabled
		public Decimal totListinoRR{get;set;}
		@auraEnabled
		public String nomeProdotto{get;set;}
		@auraEnabled
		public Boolean bPrezzoNetto{get;set;}
		@auraEnabled
		public Decimal PrezzoNetto{get;set;}
		@auraEnabled
		public Boolean bModificato{get;set;}
		@auraEnabled
		public Boolean bModificatoDistinto{get;set;}
		@auraEnabled
		public List<rigaProdWr> lstRighe{get;set;}
		@auraEnabled
		public Integer numeroRighe{get;set;}
	}

	public class rigaProdWr{
        @auraEnabled
        public String idRiga{get;set;}
        @auraEnabled
        public Integer qtyPezzi{get;set;}
		@auraEnabled
		public Decimal ListinoRR{get;set;}
		@auraEnabled
		public Decimal PrezzoNetto{get;set;}
        @auraEnabled
        public Boolean bPrezzoNetto{get;set;}
        @auraEnabled
        public Boolean bModificato{get;set;}
    }

	@auraEnabled
	public static void updatePrevForProduct(Id parameterId, List<ProductWr> listProdWr){
		String serializedProdWr = JSON.serialize(listProdWr);
		updatePrevForProductFuture(parameterId,serializedProdWr);
	}
	@future
	public static void updatePrevForProductFuture(Id parameterId,String serializedProdWr){
		List<ProductWr> listProdWr = (List<ProductWr>)JSON.deserialize(serializedProdWr,List<ProductWr>.class);
		// Map<String,Boolean> mapProdPrezzoNetto = new Map<String,Boolean>();
		// Set<String> setProdId = new Set<String>();
		List<Z_RigaOfferta__c> listRighe = new List<Z_RigaOfferta__c>();
		// for(ProductWr myProdWr :listProdWr){
		// 	setProdId.add(myProdWr.idProdotto);
		// 	mapProdPrezzoNetto.put(myProdWr.idProdotto,myProdWr.bPrezzoNetto);
		// }
		// if(!setProdId.isEmpty()){ //dovrà scrivere il Netto IQ su Z_PrezzoVendita__c
		//    listRighe = [SELECT Id,Z_Prodotto__c,Prezzo_Netto__c FROM Z_RigaOfferta__c WHERE Z_Offerta__c =: parameterId AND Z_Prodotto__c IN: setProdId];
		// }
		// for(Z_RigaOfferta__c myRiga :listRighe ){
		// 	myRiga.Prezzo_Netto__c=mapProdPrezzoNetto.get(myRiga.Z_Prodotto__c); 
		// }

		for(ProductWr myProdWr: listProdWr){
			for(rigaProdWr myrigaProdWr: myProdWr.lstRighe) {
				Z_RigaOfferta__c newRigaOff = new Z_RigaOfferta__c();
				newRigaOff.Id = myrigaProdWr.idRiga;
				newRigaOff.Prezzo_Netto__c = myrigaProdWr.bPrezzoNetto;
				newRigaOff.Z_PrezzoVendita__c = myrigaProdWr.PrezzoNetto;
				if(myrigaProdWr.ListinoRR != null && myrigaProdWr.ListinoRR != 0){
					if(myrigaProdWr.PrezzoNetto != null){newRigaOff.Z_Sconto__c = (1 - (myrigaProdWr.PrezzoNetto/myrigaProdWr.ListinoRR)) *100;}
					else{newRigaOff.Z_Sconto__c = 100;}
				}
				else{
					newRigaOff.Z_Sconto__c = 0;
				}
				/*Z_RigaOfferta__c newRigaOff = new Z_RigaOfferta__c(id=myrigaProdWr.idRiga,
                Prezzo_Netto__c=myrigaProdWr.bPrezzoNetto,
                Z_PrezzoVendita__c=myrigaProdWr.PrezzoNetto,
                Z_Sconto__c = (1 - (myrigaProdWr.PrezzoNetto/myrigaProdWr.ListinoRR)) *100);*/
				listRighe.add(newRigaOff);
			}
		}
		if(!listRighe.isEmpty()){          
			update listRighe;
		}
	}

	@auraEnabled
	public static void updateAllPrev(Id parameterId, Boolean bUpd, List<String> strGroup, String prodId, String sType){
		String serializedStringGroup = JSON.serialize(strGroup);
		updateAllPrevFuture(parameterId,bUpd,serializedStringGroup,sType);
	}
	@future
	public static void updateAllPrevFuture(Id parameterId, Boolean bUpd, String serializedStringGroup, String sType){
		Boolean bQueryUpd = !bUpd;
		List<String> strGroup = (List<String>)JSON.deserialize(serializedStringGroup,List<String>.class);
		List<Z_Gruppo_offerta__c> listGroup = new List<Z_Gruppo_offerta__c>();
		Set<Id> setIdGroup = new Set<Id>();

		String sQuery = 'SELECT Id, Prezzo_Netto__c FROM Z_RigaOfferta__c WHERE Prezzo_Netto__c =: bQueryUpd AND Z_Offerta__c =: parameterId';

		if(sType == 'Intero Preventivo'){
			 strGroup.clear();
		}
		else if(sType == 'Per Prodotto'){
			strGroup.clear();
		}

		if(!strGroup.isEmpty()){listGroup = [SELECT Id FROM Z_Gruppo_offerta__c WHERE Name IN: strGroup];}

		for(Z_Gruppo_offerta__c myGruppo : listGroup){setIdGroup.add(myGruppo.Id);}
		if(!setIdGroup.isEmpty()){sQuery = sQuery + ' AND Z_GruppOfferta__c IN: setIdGroup';}
		List<Z_RigaOfferta__c> listRighe = Database.query(sQuery);
		for(Z_RigaOfferta__c myRiga :listRighe ){
			myRiga.Prezzo_Netto__c=bUpd;
            //myRiga.Z_Sconto__c=1-myRiga.Prezzo_Vendita;
		}
		if(!listRighe.isEmpty()){           
			update listRighe;
		}
	}

	@auraEnabled
	public static List<String> getGruppi(Id parameterId){
		List<Z_Gruppo_offerta__c> listGruppi = new List<Z_Gruppo_offerta__c>();
		List<String> resultList = new List<String>();
		listGruppi = [SELECT Name FROM Z_Gruppo_offerta__c WHERE Z_Offerta__c =: parameterId];
		for( Z_Gruppo_offerta__c myGruppo : listGruppi) {
			resultList.add(myGruppo.Name);
		}
		return resultList;
	}
	@auraEnabled
	public static Z_Offerta__c getOfferta(Id parameterId){
		return [SELECT Id, Name,Opportunity__r.RecordType.Name FROM Z_Offerta__c WHERE Id =: parameterId];
	}
	@auraEnabled
	public static List<ProductWr> getRigheProdDistinct(String parameterId){
		List<ProductWr> listProdWr = new List<ProductWr>();
		List<Product2> listProd = new List<Product2>();
		//Map<Id, Product2> mapProd = new Map<Id, Product2>();
		List<Z_RigaOfferta__c> prodottiRighe = [SELECT Z_Prodotto__c,Z_PrezzoVendita__c,Prezzo_Netto__c, Z_Quantity__c, Z_TotaleListino__c, Z_PrezzoListino__c
												FROM Z_RigaOfferta__c WHERE Z_Offerta__c =: parameterId];//Group by per Z_PrezzoVendita__c
		//Map<Id, Z_RigaOfferta__c> prodottiRighe = new Map<Id, Z_RigaOfferta__c>([SELECT Z_Prodotto__c,Z_PrezzoVendita__c,Prezzo_Netto__c, Z_Quantity__c FROM Z_RigaOfferta__c WHERE Z_Offerta__c =: parameterId]);
		Set<Id> setIdProdotti = new Set<Id>();
		//Map<Id,Boolean> mapProdPrezzoNetto = new Map<Id,Boolean>();
		for(Z_RigaOfferta__c myRiga : prodottiRighe/* .values() */) {
			setIdProdotti.add(myRiga.Z_Prodotto__c);
			//mapProdPrezzoNetto.put(myRiga.Z_Prodotto__c,myRiga.Prezzo_Netto__c);
		}
		if(!setIdProdotti.isEmpty())
			/* mapProd */listProd = [SELECT Id,ProductCode,Name FROM Product2 WHERE Id IN:setIdProdotti ORDER BY ProductCode];
		for(Product2 myProd : listProd/* mapProd.values() */) {
			ProductWr prodWr = new ProductWr();
			prodWr.idProdotto = myProd.Id;
			prodWr.codiceProdotto = myProd.ProductCode;
			prodWr.qtyProdotto = 0;//Default
			prodWr.totListinoRR = 0;//Default
			prodWr.nomeProdotto = myProd.Name;
			prodWr.bPrezzoNetto = false;//Default
			prodWr.bModificato = false;
			prodWr.bModificatoDistinto = false;
			prodWr.lstRighe = new List<rigaProdWr>();
			for(Z_RigaOfferta__c myRiga : prodottiRighe/* .values() */) {
				if(myRiga.Z_Prodotto__c == myProd.Id) {
					//Insert new related row
					rigaProdWr rigaProdotto = new rigaProdWr();
					rigaProdotto.idRiga = myRiga.Id;
					rigaProdotto.qtyPezzi = myRiga.Z_Quantity__c.intValue();
					rigaProdotto.ListinoRR = myRiga.Z_PrezzoListino__c;
					//if(myRiga.Z_PrezzoVendita__c != myRiga.Z_TotaleListino__c)
					//rigaProdotto.PrezzoNetto = 0;
					//if(myRiga.Z_PrezzoVendita__c!=null){rigaProdotto.PrezzoNetto = myRiga.Z_PrezzoVendita__c;}
					rigaProdotto.PrezzoNetto = myRiga.Z_PrezzoVendita__c;
					rigaProdotto.bPrezzoNetto = myRiga.Prezzo_Netto__c;
					rigaProdotto.bModificato = false;
					prodWr.lstRighe.add(rigaProdotto);
					//Update Product attributes
					prodWr.qtyProdotto += myRiga.Z_Quantity__c.intValue();
					prodWr.totListinoRR = myRiga.Z_PrezzoListino__c;
					//prodWr.PrezzoNetto = myRiga.PrezzoNetto;
					prodWr.bPrezzoNetto = prodWr.bPrezzoNetto || myRiga.Prezzo_Netto__c;
					//prodWr.bModificatoDistinto = prodWr.bModificatoDistinto || (myRiga.Z_PrezzoVendita__c != myRiga.Z_TotaleListino__c) || prodWr.bPrezzoNetto;
				}
			}
			// if(mapProdPrezzoNetto.get(myProd.Id)!=null)
			// 	prodWr.bPrezzoNetto = mapProdPrezzoNetto.get(myProd.Id);
			// else
			// 	prodWr.bPrezzoNetto = false;
			prodWr.numeroRighe = prodWr.lstRighe.size();
			listProdWr.add(prodWr);
		}
		return listProdWr;
	}
	
	@auraEnabled
	public  static List<Z_RigaOfferta__c> getRigheProd(String parameterId,String prodId){
		List<Z_RigaOfferta__c> listRighe = new List<Z_RigaOfferta__c>();
		String sQuery = 'SELECT Id,Z_Prodotto__r.ProductCode,Z_Prodotto__r.Name,Z_GruppOfferta__r.Name,Prezzo_Netto__c, Z_PrezzoListino__c '+
						'FROM Z_RigaOfferta__c WHERE Z_Prodotto__c =: prodId AND Z_Offerta__c =: parameterId '+
						'ORDER BY Z_GruppOfferta__c';
		if(string.isblank(prodId)){return listRighe;}
		listRighe = Database.query(sQuery);
		return listRighe;
	}
}