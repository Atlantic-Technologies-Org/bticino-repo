/*
*	Autore: 		Rosa Pepe
*	Data creazione:	01/08/2012
*	Descrizione:	Pagina che mediante ricerca, consente l'abilitazione
*					delle soglie di approvazione per il MKO
*/
public class ConsoleProdotti_Controller {

	public List<String> 		listProdSel 		{get; set;}
	public List<SelectOption> 	listAllprod		    {get; set;}
	public Product2				prodotto			{get; set;}
	public List<Product2>		prodMKO			    {get; set;}
	public List<RecordType>		listRTCar  			{get; set;}
	public List<ID>	        	lRT      			{get; set;}
	public List<SelectOption>   listRT   			{get; set;}
	public boolean				viewPB   			{get; set;}
	public String 				filtroSelezionato   {get; set;}
	public String 				filtro              {get; set;}
	public boolean				errorShow			{get; set;}
	public boolean				livelliSucc			{get; set;}
	public boolean	          visualizzaProdottiSel	{get; set;}
	
	public Prodotto__C cs_prod = Prodotto__C.getInstance();
	
	public ConsoleProdotti_Controller(){
		visualizzaProdottiSel =false;
		errorShow	= false;
		prodotto    = new Product2();
		viewPB      = false;
		livelliSucc = false;
		listProdSel = new List<String>();
		listAllProd = new List<SelectOption>();
		lRT         = new List<ID>();
		listRTCar = new List<RecordType>();
		listRT    = new List<SelectOption>();
		//Recupero l'elenco dei RT escludendo gli articoli
		listRTCar = [select Id,  Name from RecordType where SobjectType = 'Product2' order by Description];
		 listRT.add(new SelectOption('--Seleziona--','--Seleziona--'));
		for(RecordType rt: listRTCar){
			if(rt.Name != cs_prod.RT_Articolo__c) {
				listRT.add(new SelectOption(rt.Id,rt.Name));
				lRT.add(rt.Id);
			}
		}
	}
	
	public void changeProd(){
		
		//for(Selectoption so :getProdotti()){
	//		if(so.getValue()==filtroSelezionato) filtro = so.getLabel();
		//}
		listAllProd.clear();
		getProdotti();
	}
	
	public List<Selectoption> getProdotti()
	{
		List<Selectoption> options = new List<Selectoption>();
		for(Product2 prod: [select id,Name,ProductCode From Product2 where isActive = true AND RecordTypeId =:filtroSelezionato order by ProductCode ])
			listAllProd.add(new SelectOption(prod.Id,prod.ProductCode+' - '+prod.Name));		
		return options;
	}
	
	public void visualizzaProdotti(){
		visualizzaProdottiSel =false;
		system.debug('!!££$$ MKO : '+prodotto.Z_MKO_Dedicato__c);
		if(prodotto.Z_MKO_Dedicato__c!=null ){
			
			//28/11/2012:ABorsani: aggiunto campo Z_ScontoBase__c
			//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
			prodMKO=[Select Id, Name,ProductCode,RecordType.Name, Z_Macrofamiglia__c, Z_Gruppo__c, Z_Squadra__c, Z_Sottogruppo__c, MrAbilitate__c, CompatibilitaSquadre__c,
							Z_MKO_Dedicato__c,Z_SOG_EXTRA__c, Z_SOG_MARGINE__c ,Z_SOG_RECUP__c,Z_ScontoBase__c , Z_ScostamentoMax__c, Z_ScontoGGMedio__c, ValoreMassimoExtrasconto__c,SogliaProgetto__c/*MRicotta 11/02/2021*/
					 from Product2 
					 where isActive = true AND Z_MKO_Dedicato__c=:prodotto.Z_MKO_Dedicato__c AND RecordTypeId IN:lRT
					 order by ProductCode];
					 
			system.debug('!!££$$ MKO lista prod : '+prodMKO);
			viewPB=true;
		}else{
			
			 viewPB=false;
			 errorShow = true;
			 String message = System.Label.AlertVisualizzaProdotti;
			 Apexpages.Message noForecast = new Apexpages.Message(Apexpages.Severity.WARNING, message);
        	 ApexPages.addMessage(noForecast);
		}
	}
	//Rpepe 13/12/12
	public void visualizzaProdottiSel(){
		
		system.debug('!!££$$ listProdsel : '+listProdsel);
		//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
		if(listProdsel.size()>0 ){
			visualizzaProdottiSel=true;
			if(!livelliSucc){
				prodMKO=[Select Id, Name,ProductCode,RecordType.Name, Z_Macrofamiglia__c, Z_Gruppo__c, Z_Squadra__c, Z_Sottogruppo__c, MrAbilitate__c, CompatibilitaSquadre__c,
								Z_MKO_Dedicato__c,Z_SOG_EXTRA__c, Z_SOG_MARGINE__c ,Z_SOG_RECUP__c,Z_ScontoBase__c , Z_ScostamentoMax__c, Z_ScontoGGMedio__c, ValoreMassimoExtrasconto__c,SogliaProgetto__c/*MRicotta 11/02/2021*/
						 from Product2 
						 where isActive = true AND Id IN:listProdsel AND RecordTypeId IN:lRT
						 order by ProductCode];
						 
				system.debug('!!££$$ MKO lista prod : '+prodMKO);
				viewPB=true;
			}else{
				viewPB=true;
				String livello;
				for(RecordType l:listRTCar){
					if(l.Id==filtroSelezionato)
						livello=l.Name;
				}
				
				List<Product2> lista = new List<Product2>();
				system.debug('!!$$%%%%%%%%%%%%   list prod sel : '+ listProdSel);
				system.debug('!!$$%%%%%%%%%%%%   filtro : '+ filtro);
				system.debug('!!$$%%%%%%%%%%%%   attiva livelli sott : '+ livelliSucc);
				system.debug('!!££$$ lrt : '+lrt);
				
				if(livello==cs_prod.RT_Macrofamiglia__c){
					
					//28/11/2012:ABorsani: aggiunto campo Z_ScontoBase__c
					//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
					prodMKO = [Select Id, Name,ProductCode,RecordType.Name, Z_Macrofamiglia__c, Z_Gruppo__c, Z_Squadra__c, Z_Sottogruppo__c, MrAbilitate__c, CompatibilitaSquadre__c,
								Z_MKO_Dedicato__c,Z_SOG_EXTRA__c, Z_SOG_MARGINE__c ,Z_SOG_RECUP__c,Z_ScontoBase__c , Z_ScostamentoMax__c, Z_ScontoGGMedio__c, ValoreMassimoExtrasconto__c,SogliaProgetto__c/*MRicotta 11/02/2021*/
							 from Product2 
							 where isActive = true AND ((Z_Macrofamiglia__c =null AND Id IN:listProdSel) OR ( Z_Macrofamiglia__c IN:listProdSel AND RecordTypeId IN:lRT ))];
					
				}
				else if(livello==cs_prod.RT_Gruppo__c){
					
					//28/11/2012:ABorsani: aggiunto campo Z_ScontoBase__c
					//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
					prodMKO = [Select Id, Name,ProductCode,RecordType.Name, Z_Macrofamiglia__c, Z_Gruppo__c, Z_Squadra__c, Z_Sottogruppo__c, MrAbilitate__c, CompatibilitaSquadre__c,
								Z_MKO_Dedicato__c,Z_SOG_EXTRA__c, Z_SOG_MARGINE__c ,Z_SOG_RECUP__c,Z_ScontoBase__c , Z_ScostamentoMax__c, Z_ScontoGGMedio__c, ValoreMassimoExtrasconto__c,SogliaProgetto__c/*MRicotta 11/02/2021*/
							 from Product2 
							 where (Z_Gruppo__c =null AND Id IN: listProdSel )OR(Z_Gruppo__c IN:listProdSel AND RecordTypeId IN:lRT ) ];
				}
				else if(livello==cs_prod.RT_Sottogruppo__c){
					
					//28/11/2012:ABorsani: aggiunto campo Z_ScontoBase__c
					//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
					prodMKO = [Select Id, Name,ProductCode,RecordType.Name, Z_Macrofamiglia__c, Z_Gruppo__c, Z_Squadra__c, Z_Sottogruppo__c, MrAbilitate__c, CompatibilitaSquadre__c,
								Z_MKO_Dedicato__c,Z_SOG_EXTRA__c, Z_SOG_MARGINE__c ,Z_SOG_RECUP__c,Z_ScontoBase__c , Z_ScostamentoMax__c, Z_ScontoGGMedio__c, ValoreMassimoExtrasconto__c,SogliaProgetto__c/*MRicotta 11/02/2021*/
							 from Product2 
							 where isActive = true AND ((Z_Sottogruppo__c=null AND Id IN:listProdSel)OR(Z_Sottogruppo__c IN:listProdSel AND RecordTypeId IN:lRT))];
				}
				else if(livello==cs_prod.RT_Squadra__c){
					
					//28/11/2012:ABorsani: aggiunto campo Z_ScontoBase__c
					//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
					prodMKO = [Select Id, Name,ProductCode,RecordType.Name, Z_Macrofamiglia__c, Z_Gruppo__c, Z_Squadra__c, Z_Sottogruppo__c, MrAbilitate__c, CompatibilitaSquadre__c,
								Z_MKO_Dedicato__c,Z_SOG_EXTRA__c, Z_SOG_MARGINE__c ,Z_SOG_RECUP__c,Z_ScontoBase__c , Z_ScostamentoMax__c, Z_ScontoGGMedio__c, ValoreMassimoExtrasconto__c,SogliaProgetto__c/*MRicotta 11/02/2021*/
							 from Product2 
							 where isActive = true AND ((Z_Squadra__c=null AND Id IN:listProdSel) OR( Z_Squadra__c IN:listProdSel  AND RecordTypeId IN:lRT )) ];
				}
			}
		}else{
			
			 viewPB=false;
			 errorShow = true;
			 String message = System.Label.AlertVisualizzaProdottiSelezionati;
			 Apexpages.Message noForecast = new Apexpages.Message(Apexpages.Severity.WARNING, message);
        	 ApexPages.addMessage(noForecast);
		}
	}
	public void salva(){
		
		/*if(prodotto.Z_MKO_Dedicato__c==null || prodotto.Z_SOG_EXTRA__c==null || prodotto.Z_SOG_RECUP__c==null || prodotto.Z_ScontoBase__c==null){
			
			errorShow = true;
			SystemMessage.messageWarning(System.Label.CampiObbligatoriConsoleProdotti);
			//String message = System.Label.CampiObbligatoriConsoleProdotti;
			//Apexpages.Message noForecast = new Apexpages.Message(Apexpages.Severity.WARNING, message);
        	//ApexPages.addMessage(noForecast);
        	
		}else{*/
		system.debug('!!$$%%%%%%%%%%%%   prodotto : '+ prodotto);
		if(listProdSel==null){
				errorShow = true;
				SystemMessage.messageWarning(System.Label.CampiObbligatoriConsoleProdotti);
		}else{
			errorShow = false;
			visualizzaProdottiSel =false;
			if(!livelliSucc){
				
				system.debug('!!$$%%%%%%%%%%%%   list prod sel : '+ listProdSel);
				//28/11/2012:ABorsani: aggiunto campo Z_ScontoBase__c
				//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
				//20201118 poc2 extrasconto aggiunto ValoreMassimoExtrasconto__c
				List<Product2> lista = [Select Id, Name,Z_MKO_Dedicato__c, Z_SOG_EXTRA__c,
											   Z_SOG_MARGINE__c, Z_SOG_RECUP__c, Z_ScontoBase__c, MrAbilitate__c, CompatibilitaSquadre__c, ValoreMassimoExtrasconto__c,SogliaProgetto__c/*MRicotta 11/02/2021*/
										from Product2 
										where isActive = true AND Id IN:listProdSel ];
										
				for(Product2 p: lista ){
					if(prodotto.Z_MKO_Dedicato__c!=null)  p.Z_MKO_Dedicato__c = prodotto.Z_MKO_Dedicato__c;
					if(prodotto.Z_SOG_EXTRA__c!=null)     p.Z_SOG_EXTRA__c = prodotto.Z_SOG_EXTRA__c;
					if(prodotto.Z_SOG_RECUP__c!=null)     p.Z_SOG_RECUP__c = prodotto.Z_SOG_RECUP__c;
					if(prodotto.Z_SOG_MARGINE__c!=null)   p.Z_SOG_MARGINE__c = prodotto.Z_SOG_MARGINE__c;
					if(prodotto.Z_ScontoBase__c!=null)    p.Z_ScontoBase__c = prodotto.Z_ScontoBase__c;
					if(prodotto.Z_ScostamentoMax__c!=null)p.Z_ScostamentoMax__c = prodotto.Z_ScostamentoMax__c;
					if(prodotto.Z_ScontoGGMedio__c!=null)  p.Z_ScontoGGMedio__c = prodotto.Z_ScontoGGMedio__c;
					//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
					//20201118 poc2 extrasconto aggiunto ValoreMassimoExtrasconto__c
					if(prodotto.ValoreMassimoExtrasconto__c!=null)  p.ValoreMassimoExtrasconto__c = prodotto.ValoreMassimoExtrasconto__c;
					if(prodotto.MrAbilitate__c!=null)  p.MrAbilitate__c = prodotto.MrAbilitate__c;
					if(prodotto.CompatibilitaSquadre__c!=null)  p.CompatibilitaSquadre__c = prodotto.CompatibilitaSquadre__c;
					if(prodotto.SogliaProgetto__c!=null)  p.SogliaProgetto__c = prodotto.SogliaProgetto__c;//MRicotta 11/02/2021


				}
				
				update lista;
				if(prodotto.Z_MKO_Dedicato__c!=null) visualizzaProdotti();
				else visualizzaProdottiSel();
			}else{
				
				String livello;
				for(RecordType l:listRTCar){
					if(l.Id==filtroSelezionato)
						livello=l.Name;
				}
				
				List<Product2> lista = new List<Product2>();
				system.debug('!!$$%%%%%%%%%%%%   list prod sel : '+ listProdSel);
				system.debug('!!$$%%%%%%%%%%%%   filtro : '+ filtro);
				system.debug('!!$$%%%%%%%%%%%%   attiva livelli sott : '+ livelliSucc);
				system.debug('!!££$$ lrt : '+lrt);
				
				if(livello==cs_prod.RT_Macrofamiglia__c){
					
					//28/11/2012:ABorsani: aggiunto campo Z_ScontoBase__c
					//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
					//20201118 poc2 extrasconto aggiunto ValoreMassimoExtrasconto__c
					lista = [Select Id, Name,Z_MKO_Dedicato__c, Z_SOG_EXTRA__c, Z_SOG_RECUP__c, Z_SOG_MARGINE__c, Z_ScontoBase__c, MrAbilitate__c, CompatibilitaSquadre__c, ValoreMassimoExtrasconto__c,SogliaProgetto__c/*MRicotta 11/02/2021*/
							 from Product2 
							 where isActive = true AND ((Z_Macrofamiglia__c =null AND Id IN:listProdSel) OR ( Z_Macrofamiglia__c IN:listProdSel AND RecordTypeId IN:lRT ))];
					
				}
				else if(livello==cs_prod.RT_Gruppo__c){
					
					//28/11/2012:ABorsani: aggiunto campo Z_ScontoBase__c
					//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
					//20201118 poc2 extrasconto aggiunto ValoreMassimoExtrasconto__c
					lista = [Select Id, Name,Z_MKO_Dedicato__c, Z_SOG_EXTRA__c, Z_SOG_RECUP__c, Z_SOG_MARGINE__c, Z_ScontoBase__c, MrAbilitate__c, CompatibilitaSquadre__c, ValoreMassimoExtrasconto__c,SogliaProgetto__c/*MRicotta 11/02/2021*/
							 from Product2 
							 where isActive = true AND ((Z_Gruppo__c =null AND Id IN: listProdSel )OR(Z_Gruppo__c IN:listProdSel AND RecordTypeId IN:lRT )) ];
				}
				else if(livello==cs_prod.RT_Sottogruppo__c){
					
					//28/11/2012:ABorsani: aggiunto campo Z_ScontoBase__c
					//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
					//20201118 poc2 extrasconto aggiunto ValoreMassimoExtrasconto__c
					lista = [Select Id, Name,Z_MKO_Dedicato__c, Z_SOG_EXTRA__c, Z_SOG_RECUP__c, Z_SOG_MARGINE__c, Z_ScontoBase__c, MrAbilitate__c, CompatibilitaSquadre__c, ValoreMassimoExtrasconto__c,SogliaProgetto__c/*MRicotta 11/02/2021*/
							 from Product2 
							 where isActive = true AND ((Z_Sottogruppo__c=null AND Id IN:listProdSel)OR(Z_Sottogruppo__c IN:listProdSel AND RecordTypeId IN:lRT))];
				}
				else if(livello==cs_prod.RT_Squadra__c){
					
					//28/11/2012:ABorsani: aggiunto campo Z_ScontoBase__c
					//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
					//20201118 poc2 extrasconto aggiunto ValoreMassimoExtrasconto__c
					lista = [Select Id, Name,Z_MKO_Dedicato__c, Z_SOG_EXTRA__c, Z_SOG_RECUP__c, Z_SOG_MARGINE__c, Z_ScontoBase__c, MrAbilitate__c, CompatibilitaSquadre__c, ValoreMassimoExtrasconto__c,SogliaProgetto__c/*MRicotta 11/02/2021*/
							 from Product2 
							 where isActive = true AND ((Z_Squadra__c=null AND Id IN:listProdSel) OR( Z_Squadra__c IN:listProdSel  AND RecordTypeId IN:lRT )) ];
				}
				
				system.debug('!!$$%%%%%%%%%%%%   lista : '+ lista);				
				for(Product2 p: lista){
					if(prodotto.Z_MKO_Dedicato__c!=null)  p.Z_MKO_Dedicato__c = prodotto.Z_MKO_Dedicato__c;
					if(prodotto.Z_SOG_EXTRA__c!=null)     p.Z_SOG_EXTRA__c = prodotto.Z_SOG_EXTRA__c;
					if(prodotto.Z_SOG_RECUP__c!=null)     p.Z_SOG_RECUP__c = prodotto.Z_SOG_RECUP__c;
					if(prodotto.Z_SOG_MARGINE__c!=null)   p.Z_SOG_MARGINE__c = prodotto.Z_SOG_MARGINE__c;
					if(prodotto.Z_ScontoBase__c!=null)    p.Z_ScontoBase__c = prodotto.Z_ScontoBase__c;
					if(prodotto.Z_ScostamentoMax__c!=null)p.Z_ScostamentoMax__c = prodotto.Z_ScostamentoMax__c;
					if(prodotto.Z_ScontoGGMedio__c!=null)  p.Z_ScontoGGMedio__c = prodotto.Z_ScontoGGMedio__c;
					//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c
					if(prodotto.MrAbilitate__c!=null)  p.MrAbilitate__c = prodotto.MrAbilitate__c;
					if(prodotto.CompatibilitaSquadre__c!=null)  p.CompatibilitaSquadre__c = prodotto.CompatibilitaSquadre__c;
					//20201118 poc2 extrasconto aggiunto ValoreMassimoExtrasconto__c
					if(prodotto.ValoreMassimoExtrasconto__c!=null) p.ValoreMassimoExtrasconto__c = prodotto.ValoreMassimoExtrasconto__c;




				}
				update lista;
				
				if(prodotto.Z_MKO_Dedicato__c!=null) visualizzaProdotti();
				else visualizzaProdottiSel();
			}
			
		}
	}
	
	public PageReference annulla(){
		return new PageReference('/apex/adminTabs');
	}
	
	public String getSconto() {return Schema.sObjectType.Product2.fields.Z_SOG_EXTRA__c.Label;}
    public String getValore() {return Schema.sObjectType.Product2.fields.Z_SOG_RECUP__c.Label;}
    public String getCodice() {return Schema.sObjectType.Product2.fields.ProductCode.Label;}
	public String getNomeP() {return Schema.sObjectType.Product2.fields.Name.Label;}
 	public String getMargine() {return Schema.sObjectType.Product2.fields.Z_SOG_MARGINE__c.Label;}
 	public String getScostamento() {return Schema.sObjectType.Product2.fields.Z_ScostamentoMax__c.Label;}
 	public String getMarginMedia() {return Schema.sObjectType.Product2.fields.Z_ScontoGGMedio__c.Label;}

	//20201019 BICSWITCHON POC2 Modalità di recupero, MrAbilitate__c, ValoreMassimoExtrasconto__c
	//20201118 poc2 extrasconto aggiunto ValoreMassimoExtrasconto__c
	public String getValoreMassimoExtrasconto() {return Schema.sObjectType.Product2.fields.ValoreMassimoExtrasconto__c.Label;}
	public String getMrAbilitate() {return Schema.sObjectType.Product2.fields.MrAbilitate__c.Label;}
	public String getCompatibilitaSquadre() {return Schema.sObjectType.Product2.fields.CompatibilitaSquadre__c.Label;}
	public String getSogliaProgetto() {return Schema.sObjectType.Product2.fields.SogliaProgetto__c.Label;}




}