/**
*	Autore:			Andrea Borsani
*	Data creazione: 07/11/2013
*	Descrizione:	Classe utilizzata sull'ominimo componente per mostrare il valore nel
*					campo cifrato
*
**/
public without sharing class IAM_ShowPassword {

	public Id recordId			{get; set;}
	public List<String> listPwd	{get; set;}
	
	public IAM_ShowPassword(){
		
		listPwd = new List<String>();
	}
	
	
	//public List<String> showValue(){
	public Account getShowValue(){
		
		Account retVal;
		
		if(String.isNotBlank(recordId)){
			
			sObject sObj = recordId.getSObjectType().newSObject();
	        
	        if(sObj instanceof Lead){
	        	
	        	List<Lead> listLead = [select id, Z_PasswordTmp__c
	        							from Lead
	        							where id=:recordId];
	        							
	        	if(!listLead.isEmpty()){
	        	
	        		
	        		String pwd = listLead[0].Z_PasswordTmp__c;
	        		
	        		integer size = pwd.length();
	        		
	        		List<String> listS = new List<String>();
	        		for(integer i=0;i<size;i++){
	        			
	        			listS.add(pwd.subString(i,i+1));
	        			
	        		}
	        		
	        		String fin ;
	        		for(String s:listS){
	        			
	        			if(fin!=null)
	        				fin += s;
	        			else
	        				fin = s;
	        			
	        			
	        		} 
	        		
	        		system.debug('$$$ pwd '+pwd);
	        		pwd +='1';// EncodingUtil.convertToHex(Blob.valueOf(pwd));
	        		
	        		
	        		
	        		retVal = new Account(Name=fin); 
	        		
	        		// = pwd.substring(0,1);
	        		
	        		system.debug('$$$ retVal '+retVal);
	        		//listPwd.add(listLead[0].Z_PasswordTmp__c);
	        		//retVal = 'ciao';
	        	}
	        }else
	        	if(sObj instanceof Contact){
	        		List<Contact> listCon = [select id, Z_PasswordTmp__c
	        							from Contact
	        							where id=:recordId];
	        							
		        	if(!listCon.isEmpty()){
		        	
		        		//retVal =  listCon[0].Z_PasswordTmp__c;
		        		//listPwd.add(listCon[0].Z_PasswordTmp__c);
		        	}
	        	}
		}
		
		//return listPwd;
		return retVal;
	} 
}