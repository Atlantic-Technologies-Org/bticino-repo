/**
* Eugenio Monticone
* Data: 5 Marzo 2009
**/

trigger Product2_bu_PropagaABILITAZIONI on Product2 (before update)
{	
	//try
	//{
		if(!TriggerUtilities.isDisableForUser()){
			
			if(AbilitazioneProdMDN.firstRun){
				
				AbilitazioneProdMDN.firstRun=false;
			 	Product2[] Prodotti = Trigger.new;
			 	
			 	Set<String> setRecTypeId = new Set<String>{Cost.RECORD_TYPE_MACROFAMIGLIA, Cost.RECORD_TYPE_SQUADRA, 
			 										Cost.RECORD_TYPE_GRUPPO, Cost.RECORD_TYPE_SOTTOGRUPPO};
			 	
			 	if(Prodotti.size()<30){
			 		
					list<Product2> ToCangePr = new list<Product2>();
				 	List<String> Negoziazioni = new List<String>();  //contiene Z_MDN__c con tutte le modalità abilitate
				 
					Schema.DescribeFieldResult F = Product2.Z_MDN__c.getDescribe();
					List<Schema.PicklistEntry> P = F.getPicklistValues();
					for(integer y=0; y<P.size(); y++)
						Negoziazioni.add(P.get(y).getValue());
				 		
				 	for(integer i=0; i<Prodotti.size(); i++){
				 	
						string idpr=Prodotti.get(i).id;
					 	Product2 OldPr = [select Z_MDN__c from product2 where id = :idpr limit 1];
					 	
					 	string ss1= (OldPr.Z_MDN__c==null)? '': OldPr.Z_MDN__c;
					 	string ss2= (Prodotti.get(i).Z_MDN__c==null)? '' : Prodotti.get(i).Z_MDN__c;			
				 	     
				     	if(!(ss1.equals(ss2))){  //attenzione ==null oppure length==0
				    	
					 		String Query='select id, Z_Macrofamiglia__c, Z_Squadra__c, Z_Gruppo__c, Z_Sottogruppo__c, Z_MDN__c  from Product2 '+
					 			  //'where RecordTypeId !=\''+Cost.RECORD_TYPE_ARTICOLO+'\' and (Z_Macrofamiglia__c =\''+idpr+'\' or Z_Squadra__c =\''+idpr+
					 			  	'where recordtypeId in :setRecTypeId and (Z_Macrofamiglia__c =\''+idpr+'\' or Z_Squadra__c =\''+idpr+
					 			  		 '\' or Z_Gruppo__c =\''+idpr+'\' or Z_Sottogruppo__c =\''+idpr+'\')';
					 				 		 
					 		String RicItem1='';
					 		String RicItem2='';
					 		list<String> Nuovi = new List<String>();
					 		list<String> Vecchi = new List<String>();
					 		String Agg='';
					 		String Tolt='';
					 		Vecchi.addall(ss1.split(';',-1));
					 		Nuovi.addall(ss2.split(';',-1));
				 		 
					 		for(String item : Nuovi)
					 			if(item!= null && !ss1.contains(item)){
					 	 			 RicItem1 = RicItem1+' Z_MDN__c excludes(\''+item+'\') or'; 
					 	 			 Agg = Agg+item+';';
					 			}
							
					 		if(RicItem1.length() > 3)
					 			Query = Query+' and (('+RicItem1.substring(0, RicItem1.length()-2)+') or' ;	
					 		else		
					 			Query = Query+' and ( ';
				 				 		 		
					 		for(String item : Vecchi)
					 	 		if(item!= null && !(ss2.contains(item))){ 
					 	 			 RicItem2 = RicItem2+' Z_MDN__c includes(\''+item+'\') or';
					 	 			 Tolt = Tolt+item+';';
					 	 		}
				 		
					 		if(RicItem2.length() > 2)
			 					Query = Query+' ( '+RicItem2.substring(0, RicItem2.length()-2)+' ))' ; 
					 		else		
				 		 		Query = Query.substring(0, Query.length()-2)+' ) ';	
				 		 
					 		 system.debug('$$$ query '+query); 		 			    		
					     	 ToCangePr = Database.query(Query); 
					     	 //[select id from Product2 where RecordTypeId != IdArticolo and (Famiglia__c = :Prodotti.get(i) or Gruppo__c = :Prodotti.get(i) or 
					     	 //Sottogruppo__c = :Prodotti.get(i)) and Z_MDN__c like Query];
			
					    	for(Product2 ItemPr : ToCangePr){	 
					    	 		 		
								String MDN=''; 				 
								if(ItemPr.Z_MDN__c == null || ItemPr.Z_MDN__c.length() == 0)
				 	 				MDN=Agg;
				 	 			else	 	 
							 		for(String itemNe : Negoziazioni)
			 							if(( ItemPr.Z_MDN__c.contains(itemNe) && !Tolt.contains(itemNe)) || Agg.contains(itemNe))
			 	 				 			 MDN+=itemNe+';';
				 							
				 	 					
				 				 if(MDN.length() > 1)	
					 	 	 	 	MDN=MDN.substring(0,MDN.length()-1);
					 	 	 	 ItemPr.Z_MDN__c = MDN;
						 	}
					 		 
				     	} //if(!(ss1.equals(ss2)))
			 		
			 			update ToCangePr;
				 	 
					} //for(integer i=0; i<Prodotti.size(); i++)
				} //if(Prodotti.size()<30)	
			} //if(AbilitazioneProdMDN.firstRun)
		} //if(!TriggerUtilities.isDisableForUser())
	
	//}catch(Exception e){
	//	
	//	System.assert(false,SystemMessage.getErrorString('Product2_bu_PropagaABILITAZIONI',e));
	//}	
}