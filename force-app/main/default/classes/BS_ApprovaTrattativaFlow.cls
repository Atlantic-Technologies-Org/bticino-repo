global class BS_ApprovaTrattativaFlow {
    
    @InvocableMethod
    public static List<String> approvaFlow(List<String> parameterIdList){
        List<String> risultato = new List<String>();
        Id parameterId = parameterIdList[0];
        Trattativa__c tratt = BS_RichiediApprovazioneController.getTrattativa(parameterId);       
        String result0 = BS_RichiediApprovazioneController.approva(tratt);        
        risultato.add(result0);
        return risultato;
    }
}