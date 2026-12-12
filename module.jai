#import "Basic";

/*
This is a thing when you have a fixed array of items, and you want to store items
at arbitrary incides and recall which ones are used or not.
*/
Index_Pool :: struct(capacity: int) {
    #assert capacity >= 0 && capacity <= 0xffff_ffff;
    current_index: u32; // Exclusive high-water mark; freeing does not lower it.
    free_indices: [capacity] u32;
    free_count: u32;
    reserved_count: u32;
    occupied: [capacity] bool;
}

init :: (pool: *Index_Pool($capacity), reserved_count: u32 = 0) -> bool {
    if reserved_count > capacity return false;
    pool.current_index = reserved_count;
    pool.free_count = 0;
    pool.reserved_count = reserved_count;
    for *occupied, index: pool.occupied occupied.* = cast(u32) index < reserved_count;
    return true;
}

deinit :: (pool: *Index_Pool($capacity)) {
    init(pool);
}

alloc_index :: (pool: *Index_Pool($capacity)) -> u32, bool {
    index: u32;
    if pool.free_count > 0 {
        pool.free_count -= 1;
        index = pool.free_indices[pool.free_count];
    } else {
        if pool.current_index >= capacity return 0, false;
        index = pool.current_index;
        pool.current_index += 1;
    }
    pool.occupied[index] = true;
    return index, true;
}

index_is_allocated :: (pool: *Index_Pool($capacity), index: u32) -> bool {
    return index < pool.current_index && pool.occupied[index];
}

free_index :: (pool: *Index_Pool($capacity), index: u32) -> bool {
    if index < pool.reserved_count || !index_is_allocated(pool, index) return false;
    pool.occupied[index] = false;
    pool.free_indices[pool.free_count] = index;
    pool.free_count += 1;
    return true;
}
