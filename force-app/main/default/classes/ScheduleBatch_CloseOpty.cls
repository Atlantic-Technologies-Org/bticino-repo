/**
 * Created by MRicotta on 21/01/2021.
 */

global class ScheduleBatch_CloseOpty implements Schedulable {
    global void execute(SchedulableContext SC) {
        Database.executeBatch(new Batch_CloseOpty());
    }
}