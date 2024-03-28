public class BS_CreaRighePreventivoController {
    @AuraEnabled
	public static String generaGruppoRighe(Id recordId,List<Product2> productList, String selectedGroup, String groupName) {
		system.debug('BS_GeneraGruppoRigheController ' + recordId + ' ' + selectedGroup + ' ' + productList);
		String returnString = '';
		List<Z_RigaOfferta__c> insertRigheList = new List<Z_RigaOfferta__c>();

		Boolean soloRighe = true;
		try{
            Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
			if(selectedGroup=='new'){

				gruppo.Name = groupName;
				gruppo.Z_Offerta__c = recordId;
				insert gruppo;
				selectedGroup = gruppo.Id;
				soloRighe = false;
			} else {
                gruppo = [SELECT Name, Id FROM Z_Gruppo_offerta__c WHERE Id = :selectedGroup];
            }

            //Boolean saveRighe = save(productList,selectedGroup,recordId);

			/*for(Product2 prod : productList){
				Z_RigaOfferta__c nuovaRiga = new Z_RigaOfferta__c();
				nuovaRiga.Z_Prodotto__c = prod.Id;
				nuovaRiga.Z_GruppOfferta__c = selectedGroup;
				nuovaRiga.Z_Offerta__c = recordId;
                nuovaRiga.Z_Quantity__c = prod.Z_Quantit_confezione__c;
				insertRigheList.add(nuovaRiga);
			}

			insert insertRigheList;*/
            Boolean saveRighe = UtilPreventivo.saveRighePreventivo(productList,gruppo,recordId);

            if(saveRighe){
                if(soloRighe){
    				returnString = 'Le righe di preventivo di sistema sono state inserite correttamente';
    			} else {
    				returnString = 'Il nuovo gruppo e le relative righe di preventivo di sistema sono state inserite correttamente';
    			}
            } else {
                returnString = 'Si è verificato un errore, contatta l\'amministratore di sistema';
            }


		} catch (Exception e ) {
			returnString = e.getmessage();
          	throw new aurahandledException(e.getmessage());
        }
        return returnString;

	}



}