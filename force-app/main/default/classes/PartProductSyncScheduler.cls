public class PartProductSyncScheduler implements Schedulable {
    public void execute(SchedulableContext sc) {
        PartProductSyncService.syncPartsWithProducts();
    }

    // Schedule job to run daily at 6 AM GMT
    public static void scheduleDailyJob() {
        String cronExp = '0 0 6 * * ?';
        System.schedule('Parts to Products Sync', cronExp, new PartProductSyncScheduler());
    }
}