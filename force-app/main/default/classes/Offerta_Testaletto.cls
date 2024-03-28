/**
*	Autore:			Andrea Borsani
*	Data creazione: 19/06/2013
*	Descrizione:	Classe per l'elaborazione dei testaletto	
*
**/
public class Offerta_Testaletto {

	static Map<String,Map<String,String>>	mCampiAllObject = new Map<String,Map<String,String>>();
	
	public static boolean readRow(String row, integer index, integer righeHeaderDaIgnorare, integer numMaxRighe, 
				 				  String artTestObjName,
				 				  Z_Configuration_File__c config,Z_Configuration_Fields_Details__c tmpConfigField,
				 				  Map<Integer,Z_Configuration_Fields_Details__c> mappaCampiSep, 
				 				  List<Object> listObjValue, Map<String, Z_Gruppo_offerta__c> mapGrpOffInfo, 
				 				  String grpNameAdded, List<Z_ArticoloTestaletto__c> listArtTest,
				 				  Map<String, List<Z_ArticoloTestaletto__c>> mapGroupArtTest,
				 				  Map<String,List<Z_Configuration_Fields_Details__c>> mappaCampiPosizione,
				 				  Map<String, String> mCampiArtTest, boolean isGroupByGruppo, 
				 				  Z_Offerta__c offerta, Set<String> setGroupName,
				 				  Map<String, List<Z_ArticoloTestaletto__c>> mapProdCodeArtTest, 
				 				  Set<String> setProdCode,List<String> listProdCode){
		boolean retVal = true;
		
		sObject sObjArtTest;
		boolean skipRiga = false;
		String[] riga;
		String nomeApiCampo;
        		
        String lastGrp;
        
	 	//Salto le righe che non devo leggere
	 	if(index<=righeHeaderDaIgnorare ){
	 		system.debug('### salto riga '+index);
	 		return retVal;
	 	}else
	 		if(numMaxRighe!=-1 && index > numMaxRighe){
	 			
	 			SystemMessage.messageWarning('Elaborazione file limitata per raggiungimento numero massimo di righe presunte nel file: ['+numMaxRighe+
	 										']. Verificare l\'effettiva importazione delle righe previste. In caso di necessita\' contattare l\'amministratore del sistema');
	 			//break;
	 			return false;
	 		}
	 	system.debug('### row: ['+row+']');
        	 	
	 		//********* Controllo la configurazione del file
	 		
	 		//...se è un file CSV separato da un carattere
	 		if(config.Z_Tipologia_separazione__c=='Separatore'){
	 			
	 			
        	 	String tmpSep = String.escapeSingleQuotes(config.Z_Separatore__c);
	 			skipRiga = false;
	 			
	 			//system.debug('### tmpSep '+tmpSep+ ' (tmpSep==\'|\') '+(tmpSep=='|'));
	 			if(tmpSep=='|')
	 				tmpSep='\\|';
	 			
	 			//riga = row.split(config.Z_Separatore__c);
	 			riga = row.split(tmpSep);
	 				
        	 	sObjArtTest = new Z_ArticoloTestaletto__c();
        	 	
        	 	//Viene creata la mappa 
        	 	Integer totCols = riga.size();
	        	 	
        	 	//Verifico se la riga debba essere ignorata in quanto separatrice di linee
        		if(!config.Z_LineeSeparate__c || (config.Z_LineeSeparate__c && !riga[0].startsWith(tmpSep))){
        			
        			//system.debug('### totCols '+totCols);
	        	 	//Scorro le colonne della singola riga
	        	 	for(Integer i=0; i<totCols;i++){
	        	 		
	        	 		//Recupero le informazioni relative al campo
	        	 		//String labelCampoCfg = mappaCampiSep.get(i+1)
	        	 		tmpConfigField = mappaCampiSep.get(i+1);
	        	 		system.debug('### tmpConfigField: '+tmpConfigField);
	        	 				
	        	 		if(tmpConfigField!=null){
	        	 			
	        	 			String labelCampoCfg = tmpConfigField.Z_Tipo_campo__c;
	        	 			if(labelCampoCfg!=null){
	        	 				
		        	 			nomeApiCampo = mCampiArtTest.get(labelCampoCfg);
		        	 			
		        	 			if(nomeApiCampo==null){
		        	 				SystemMessage.MessageError('Errore configurazione mappatura campi. '+
		        	 							'Etichetta ['+labelCampoCfg+'] non individua alcun campo fisico su "'+
		        	 								Schema.SObjectType.Z_RigaOfferta__c.getLabel()+'".Contattare l\'amministratore.');
		        	 				return null;
		        	 			}
			        	 			
		        	 			Object value;
		        	 			listObjValue.clear();
		        	 				
		        	 			//Prepara gli oggetti per il caricamento in SF
		        	 			if(!elaboraSObjects(tmpConfigField, artTestObjName, sObjArtTest, nomeApiCampo,  value,
			        						riga, riga[i], index, mapGrpOffInfo, listObjValue, mapProdCodeArtTest, setProdCode, listProdCode))
		        	 				return null;
		        	 			
		        	 			//system.debug('### listObjValue[0] '+listObjValue[0]+ ' - value '+value+' - tmpConfigField '+tmpConfigField);
		        	 			//
		        	 			//1) Qualora il campo sia stato identificato fra quelli per saltare la riga
		        	 			//2) il campo risulta effettivamente vuoto
		        	 			// 	allora la riga sarà ignorata
		        	 			if(tmpConfigField.Z_SaltaRiga__c && (listObjValue[0]==null || ((String)listObjValue[0]).trim()=='')){
		        	 				skipRiga = true;
		        	 				//break;
		        	 				
		        	 			}
	        	 			} //if(labelCampoCfg!=null)
	        	 		} //if(tmpConfigField!=null)
	        	 	} //for(Integer i=0; i<totCols;i++)
	        	 	system.debug('### sObjArtTest: '+sObjArtTest);
		        	 	
	        	 	if(!skipRiga){	//Se la riga è valida, viene aggiunta fra quelle da inserire
		        	 	
		        	 	//Qualora il nome del gruppo non fosse presente nel file
		        	 	// raggruppo le righe con una chiave fittizia
		        	 	if(!config.Z_Linea_inclusa_nel_file__c){
		        	 		        	 		
		        	 		if(!mapGroupArtTest.containsKey(grpNameAdded))
								mapGroupArtTest.put(grpNameAdded, new List<Z_ArticoloTestaletto__c>{(Z_ArticoloTestaletto__c)sObjArtTest});
							else
								mapGroupArtTest.get(grpNameAdded).add((Z_ArticoloTestaletto__c)sObjArtTest);
		        	 	
		        	 	}
		        	 	
						system.debug('### sObjArtTest '+sObjArtTest);
	    	 			Z_ArticoloTestaletto__c artTest = (Z_ArticoloTestaletto__c)sObjArtTest;
	    	 			artTest.Z_Offerta__c			= offerta.id;
	    	 			
	    	 			listArtTest.add(artTest);
    	 			
	        	 	}
        		} //if(!config.Z_LineeSeparate__c || (config.Z_LineeSeparate__c && !riga[0].startsWith(tmpSep))))  \\config.Z_SeparatoreLinea__c)))
				
	 		} //if(config.Z_Tipologia_separazione__c=='Separatore')
	 		else if(config.Z_Tipologia_separazione__c=='Posizionale'){
	 			
	 			sObjArtTest = new Z_ArticoloTestaletto__c();
	 			skipRiga = false;
	 			boolean isNewLinea = false;
    	 			
    	 		system.debug('### mappaCampiPosizione.keyset() '+mappaCampiPosizione.keyset());
    	 		
	 			for(String s: mappaCampiPosizione.keyset())
	 				//08/10/2018:ABorsani:aggiunto per distinguere i campi con la stessa etichetta
	 				for(Z_Configuration_Fields_Details__c cfd: mappaCampiPosizione.get(s)){
		 				
		 				//08/10/2018:ABorsani: sostituita
		 				tmpConfigField 			= cfd;//mappaCampiPosizione.get(s);
		 				//
		 				Integer posizioneStart 	= Integer.valueOf(tmpConfigField.Z_Posizione_iniziale__c);
		 				Integer lunghezza 		= Integer.valueOf(tmpConfigField.Z_Lunghezza__c);
		 				Integer posizioneEnd 	= posizioneStart+lunghezza;
		 				nomeApiCampo 			= mCampiArtTest.get(s);
		 				listObjValue.clear();
		 				
		 				system.debug('### Campo: '+s+' - nomeApiCampo: '+nomeApiCampo 
		 							+' - PosizioneStart: '+posizioneStart+ ' - Lunghezza: '+lunghezza
		 							+' - PosizioneEnd: '+posizioneEnd+'\n### row.length() '+row.length()+'\nrow '+row);
		 							//+' - row.substring(posizioneStart,posizioneEnd): '+row.substring(posizioneStart,posizioneEnd));
		 				
		 				if(posizioneEnd>row.length())
		 					posizioneEnd = row.length();
		 				
		 				String sVal = String.valueOf(row.substring(posizioneStart,posizioneEnd)).trim(); 					
	 					String separatoreLinea = config.Z_SeparatoreLinea__c!=null? config.Z_SeparatoreLinea__c : '';
	 					
	 					//Verifico se la riga debba essere ignorata in quanto separatrice di linee
	        			if(!config.Z_LineeSeparate__c || (config.Z_LineeSeparate__c && !sVal.startsWith(separatoreLinea) ||
	        				(config.Z_LineeSeparate__c && !row.startsWith(config.Z_PrefissoLinea__c)))){
	 					
	 						if(nomeApiCampo==null){
	        	 				SystemMessage.MessageError('Errore configurazione mappatura campi. '+
	        	 							'Etichetta ['+s+'] non individua alcun campo fisico su "'+
	        	 								(tmpConfigField.Z_CampoArtTest__c ? sObjectType.Z_ArticoloTestaletto__c.getLabel() : sObjectType.Z_RigaOfferta__c.getLabel())+'".Contattare l\'amministratore.');
	        	 				return false;
	        	 			}
	        	 			
				        	Object value;
			        	 	listObjValue.clear();
			        	 			
				        	//Prepara gli oggetti per il caricamento in SF	
				        	if(!elaboraSObjects(tmpConfigField, artTestObjName, sObjArtTest, nomeApiCampo,  value,
				        						riga, sVal, index, mapGrpOffInfo, listObjValue, mapProdCodeArtTest, setProdCode, listProdCode))
				        	 	 return false;
				        	
			        	 	
	        	 			//1) Qualora il campo sia stato identificato fra quelli per saltare la riga
	        	 			//2) il campo risulta effettivamente vuoto
	        	 			// 	allora la riga sarà ignorata
	        	 			if(tmpConfigField.Z_SaltaRiga__c && (listObjValue[0]==null || ((String)listObjValue[0]).trim()=='')){
	        	 				skipRiga = true;
	        	 				//break;
	        	 				return retVal;
	        	 			}
	        	 			
	        			} //if(!config.Z_LineeSeparate__c || (config.Z_LineeSeparate__c && !sVal.startsWith(config.Z_SeparatoreLinea__c)))
						else{
							
							if(config.Z_LineeSeparate__c && row.startsWith(config.Z_PrefissoLinea__c) && isGroupByGruppo){
							
								String lineaGrp = row.replace(config.Z_PrefissoLinea__c,'').trim();
								lastGrp = lineaGrp;
								isNewLinea = true;
								mapGroupArtTest.put(lineaGrp, new List<Z_ArticoloTestaletto__c>{});
								
								if(!setGroupName.contains(lineaGrp))
									setGroupName.add(lineaGrp);
									
								skipRiga = true;
								return retVal;
							}else{
							
								skipRiga = true;
								//break;
								return retVal;
							}
						}
						
		 			}
	 			
	 			
	 			if(!skipRiga){
	 				
	 				//Qualora il nome del gruppo non fosse presente nel file
	        	 	// raggruppo le righe con una chiave fittizia
	        	 	if(!config.Z_Linea_inclusa_nel_file__c){
	        	 		//system.debug('### linea non inclusa: mapGroupArtTest '+mapGroupArtTest+ ' - grpNameAdded '+grpNameAdded);
	        	 		
	        	 		if(!mapGroupArtTest.containsKey(grpNameAdded))
							mapGroupArtTest.put(grpNameAdded, new List<Z_ArticoloTestaletto__c>{(Z_ArticoloTestaletto__c)sObjArtTest});
						else
							mapGroupArtTest.get(grpNameAdded).add((Z_ArticoloTestaletto__c)sObjArtTest);
						
	        	 	}else{
	        	 		
	        	 		//23/04/2013:ABorsani: verifico se la riga elaborata non è un gruppo per poterla
	        	 		//						associare al gruppo da creare
	        	 		if(config.Z_LineeSeparate__c && !isNewLinea && isGroupByGruppo)
							mapGroupArtTest.get(lastGrp).add((Z_ArticoloTestaletto__c)sObjArtTest);
	        	 	}
    	 			
    	 			system.debug('### sObjArtTest '+sObjArtTest);
    	 			Z_ArticoloTestaletto__c artTest = (Z_ArticoloTestaletto__c)sObjArtTest;
    	 			artTest.Z_Offerta__c		= offerta.id;
    	 			
    	 			listArtTest.add(artTest);
	 			} //if(!skipRiga)
	 			
	 			
	 		} //if(config.Z_Tipologia_separazione__c=='Posizionale')    	 		
    	//} //for(String row: document.Body.toString().split('\n'))		
		
		return retVal;
	}
	

	//elaboraSObjects(SOBJECT:Z_Configuration_Fields_Details__c, 
	//String, String, SObject, SObject, String, Object, 
	//LIST<String>, String, Integer, LIST<Object>)	
	
	public static boolean elaboraSObjects(Z_Configuration_Fields_Details__c tmpConfigField, 
							String artTestObjName, sObject sObjArtTest, String nomeApiCampo, 
							Object value,List<String> riga,	String cellValue,integer rowIndex, 
							Map<String, Z_Gruppo_offerta__c> mapGrpOffInfo, List<Object> listObjValue,
							Map<String, List<Z_ArticoloTestaletto__c>> mapProdCodeArtTest, Set<String> setProdCode, List<String> listProdCode){
	
		boolean retVal = false;
		String tmpString;
		
		system.debug('### tmpConfigField.Z_CampoArtTest__c '+tmpConfigField.Z_CampoArtTest__c+' - nomeApiCampo '+nomeApiCampo);
		if(tmpConfigField.Z_CampoArtTest__c){
		
			//Data l'etichetta del campo ricavo il nome e invoco la funzione che mi restituisce
	 		//il valore nel formato del campo
	 		
	 		value = formatValueField(artTestObjName,nomeApiCampo,cellValue);
	 		
			if(nomeApiCampo=='z_prodotto__c'){
			
				tmpString = String.valueOf(value);
				
				if(tmpString!=null){
						
					tmpString = tmpString.trim();
					
   					system.debug('### z_prodotto__c '+tmpString);
			       	if(tmpString!='')
			       		if(!setProdCode.contains(tmpString)){
			       			setProdCode.add(tmpString);
			       			listProdCode.add(tmpString);
			       		}
			       	
 					value= tmpString;	 					
			        	
			        //system.debug('### tmpString -prefisso  '+tmpString);
			        
			        //Mappa <Codice Prodotto> - <lista articoli testaletto>  				
 					if(!mapProdCodeArtTest.containsKey(tmpString))
						mapProdCodeArtTest.put(tmpString, new List<Z_ArticoloTestaletto__c>{(Z_ArticoloTestaletto__c)sObjArtTest});
					else
						mapProdCodeArtTest.get(tmpString).add((Z_ArticoloTestaletto__c)sObjArtTest);
					
				} //if(tmpString!=null)
				
			}else
				sObjArtTest.put(nomeApiCampo,value);
			
			
			listObjValue.add(value);
		
			retVal = true;
		}
	
		return retVal;	
	}
	
	static Object formatValueField(String SObjectName,String fieldName,String value){
    	system.debug('### SObjectName: '+SObjectName + ' ### fieldName: '+fieldName +' ### value: '+value);
    	String tipo;
    	Object val;
    	
    	if(mCampiAllObject.get(SObjectName)!=null){
    		
    		if(mCampiAllObject.get(SObjectName).get(fieldName)!=null){
    			tipo=mCampiAllObject.get(SObjectName).get(fieldName);
    		}else{
    			Schema.SObjectField campo = Schema.getGlobalDescribe().get(SObjectName).getDescribe().fields.getMap().get(fieldName);
    			if(campo!=null){
    				tipo = String.valueOf(campo.getDescribe().getSOAPType()).toUpperCase();
    				mCampiAllObject.get(SObjectName).put(fieldName,tipo);
    			}
    		}
    		
    	}else{
    		
    		Map<String,String> mField = new Map<String,String>();
    		Schema.SObjectField campo = Schema.getGlobalDescribe().get(SObjectName).getDescribe().fields.getMap().get(fieldName);
			if(campo!=null){
				tipo = String.valueOf(campo.getDescribe().getSOAPType()).toUpperCase();
				mField.put(fieldName,tipo);
				mCampiAllObject.put(SObjectName,mField);
			}
			
    	}
		
		if(value!=null)
			value= value.trim();
		
    	if(tipo=='STRING')
 			val = String.valueOf(value).trim();
 		else if(tipo=='DOUBLE'){
 			
 			if(value!='')
 				val = Decimal.valueOf(value.replace(',','.'));
 				
 		}else if(tipo=='ID')
    			val = String.valueOf(value);

    	return val;
    }

}