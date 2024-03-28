/**
*	Autore:			Andrea Borsani
*	Data creazione:	11/02/2014
*	Descrizione:	Classe con metodi/classi di utilità per il Content Management
*
**/
public class Util_Content {

	//public static void addContentVersions(List<Util_Content.CustContent> listCont, List<ContentVersion> listContTot){
	public static void addContentVersions(List<Util_Content.CustConWrapper> listCont, List<ContentVersion> listContTot){
		
		Map<String, Util_Content.CustConWrapper> mapCont = new Map<String, Util_Content.CustConWrapper>();
		
		if(!listContTot.isEmpty())
        	for(ContentVersion cv : listContTot) {
                if(cv.Title.contains('File Over 10m')) {
                    if(cv.VersionNumber != '1') {
                        //listCont.add(new Util_Content.CustContent(cv));
                        
                        addContent(listCont, cv, mapCont);
                    }
                } else {
                    //listCont.add(new Util_Content.CustContent(cv));
                    
                    addContent(listCont, cv, mapCont);
                }
        	} //for(ContentVersion cv
        	
	}
	
	//Metodo che popola la struttura dati da mostrare nei layout di richiesta preventivo e offerta
	static void addContent(List<Util_Content.CustConWrapper> listCont, ContentVersion cv, Map<String, Util_Content.CustConWrapper> mapCont){
		
		//Determino se il contenuto è sul preventivo o relativo all'offerta del preventivo
		String objId = cv.Z_Offerta__c; //(cv.Z_Offerta__c!=null? cv.Z_Offerta__c : cv.Z_RichiestaPreventivo__c); /*Dario Buitta 2023-09-08 Pulizia
		
        if(!mapCont.containsKey(objId)){
        	
        	String name = cv.Z_Offerta__r.Name; //(cv.Z_Offerta__c!=null? cv.Z_Offerta__r.Name : cv.Z_RichiestaPreventivo__r.Name); /*Dario Buitta 2023-09-08 Pulizia
        	
        	Util_Content.CustConWrapper ccw = new Util_Content.CustConWrapper(name,new CustContent(cv));
        	mapCont.put(objId, ccw);
        	listCont.add(ccw);
        		
        }else{
        	
        	Util_Content.CustConWrapper ccw = mapCont.get(objId);
        	ccw.addCV(new CustContent(cv));
        }

	}

	public class CustContent{
		
		public ContentVersion cv	{get; set;}
		public String cvFileExt		{get; set;}
		
		public CustContent(ContentVersion cv){
			
			this.cv = cv;
			integer i= cv.PathOnClient.lastIndexOf('.');
			cvFileExt = i>-1? cv.PathOnClient.subString(i+1).toUpperCase(): cv.FileType;
		}
	}
	
	//28/03/2014:ABorsani: creata classe per distinguere i file della richiesta preventivo e delle singole offerte
	public class CustConWrapper{
		
		public String name	{get; set;}
		public List<CustContent> listCC	{get; set;}
		
		/*
		public CustConWrapper(String name, List<CustContent> listCC){
			
			this.name 	= name;
			this.listCC = listCC;
		}
		*/
		
		public CustConWrapper(String name, CustContent cc){
			
			this.name 	= name;
			this.listCC = new List<CustContent>{cc};
		}
		
		public void addCV(CustContent cc){
			
			listCC.add(cc);
		}
	}
	
	//25/03/2014:ABorsani: restituisce l'area di lavoro preposta per la region
	public static List<ContentWorkspace> getAreaLavoroPrev(RichPrevCost__c rpcCS, String region){
		
        return [SELECT Id, Name
                FROM ContentWorkspace 
                WHERE Name = :(rpcCS.AreaLavoro__c+' - '+region)];
	}
	
}