/*
	Autore:Andrea Borsani
	Data creazione: 16/05/2011
	Descrizione: inoltra la chiamata a un numero di telefono indicato nei campi dell'oggetto
*/
public class OutboundCalls {
	
	public Map <String, Schema.SObjectField> mapFields {get; set;}
 	public Map <String, String> mapPhoneFields {get; set;}
 	public String selectedPhoneField {get;set;}
 	public List<Selectoption> listPhoneFields {get;set;}
 	public boolean toRender {get;set;}
 	private String query;
 	public List<String> phoneFields {get;set;}
 	private String objectId=null;
 	public boolean isToGoBack {get;set;}
 	
 	public String formatSelectedPhoneField {get;set;}
 	
    public OutboundCalls(ApexPages.StandardController stdController) 
    {
        listPhoneFields=new List<Selectoption>();
        phoneFields=new List<String>();
        mapPhoneFields=new Map <String, String>();
        objectId=stdController.getId();

       	//Recupero l'elenco dei campi presenti sull'oggetto (Caso)
		mapFields = stdController.getSubject().getSObjectType().getDescribe().fields.getMap();
		
		for(Schema.SObjectField sObjfield : mapFields.values())
		{
			//Recupero le informazioni del campo
    		schema.describefieldresult dfr = sObjfield.getDescribe();
    		
    		system.debug('$$$ FIELD - '+dfr.getName()+' - SOAP Type '+dfr.getSoapType().name()+
    		' - TYPE '+dfr.getType().name()+' - FieldLocalName '+dfr.getLocalName());   
    		
    		    		
    		//Verifico che il tipo del campo sia di tipo 'Phone'  
    		//if(dfr.getType().name()=='Phone' && !dfr.getName().toLowerCase().contains('fax'))
    		if((dfr.getType().name()=='Phone' && !dfr.getName().toLowerCase().contains('fax')) ||
    		   ((dfr.isCalculated() && dfr.getType().name()=='String') &&
    		    (dfr.getName().toLowerCase().contains('cell') || dfr.getName().toLowerCase().contains('telefono') ))
    		   )
        	{
        		//system.debug('$$$ found field');
        		//Costruisco la clausola "Select" per l'interrogazione
        		if(query==null)
        			query=dfr.getName()+',';
        		else
        			query +=dfr.getName()+',';
        		
        		//Aggiungo il campo alla lista
        		phoneFields.add(dfr.getName());
        		
        		//Aggiungo la coppia campo-etichetta alla mappa
        		mapPhoneFields.put(dfr.getName(), dfr.getLabel());
        	} //if(dfr.getType().name()=='Phone')
        } //for(Schema.SObjectField sObjfield : mapFields.values())

        toRender = listPhoneFields.isEmpty()?false:true;
        
        //Se non sono presenti dei campi telefonici, esco dal metodo
        if(query!=null)
        {
        	//RECUPERO I CAMPI TELEFONO DELL'OGGETTO
        	system.debug ('$$$ QUERY='+'SELECT '+query.substring(0,query.length()-1)+
        	               ' FROM '+stdController.getRecord().getSObjectType().getDescribe().getName()+
        	               ' WHERE id=\''+stdController.getId()+'\' limit 1');
       	               
        	List<Sobject> listSObject=database.query('SELECT '+query.substring(0,query.length()-1)+
        	               ' FROM '+stdController.getRecord().getSObjectType().getDescribe().getName()+
        	               ' WHERE id=\''+stdController.getId()+'\'');
        	            
        	if(!listSObject.isEmpty())
        	{
        		//Recupero il primo ed unico oggetto(Caso)
        		SObject sObj=listSObject.get(0);
        		
        		boolean isSelected=false;
        		
        		//Scorro i campi telefonici presenti nella lista
        		for(String field:phoneFields)
        		{
        			//system.debug('$$$ VALORE CAMPO '+field+': '+sObj.get(field));
        			//Il valore del campo telefonico deve essere diverso da NULL, 
        			//pena l'eccezione in fase di inserimento nella picklist
        			if(sObj.get(field)!=null)
        			{
        				if(!isSelected)
        				{
        					//Seleziono il primo campo nella picklist
        					selectedPhoneField=(String)sObj.get(field);
        					formatSelectedPhoneField = formatNumber(selectedPhoneField);
        					isSelected=true;
        				}
        				
        				//Aggiungo un elemento alla picklist
        			    listPhoneFields.add(
        			   			new Selectoption((String)sObj.get(field),
        			   							//Concateno l'etichetta del campo assieme al suo valore
        			            		         mapPhoneFields.get(field).toUpperCase()+' - '+(String)sObj.get(field)
        			                    		)
        			                   );
        			   toRender = true;
        			} //if(sObj.get(field)!=null)
        		} //for(String field:phoneFields)
        	} //if(s!=null && s.size()>0)
        } //if(query!=null)
    }

	public void DoOutboundCall()
	{
		formatSelectedPhoneField = formatNumber(selectedPhoneField);
	}
	
	private String formatNumber(String phoneNumber)
	{
		return phoneNumber.replace('.','').replace('/', '').replace('-','').replace(' ','');
	}    
}