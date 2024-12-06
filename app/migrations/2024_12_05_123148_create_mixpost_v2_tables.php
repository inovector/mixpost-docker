<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Inovector\Mixpost\Models\Service;

return new class extends Migration {
    public function up()
    {
        if (Schema::hasTable('mixpost_services')) {
            if (Schema::hasColumn('mixpost_services', 'credentials') && !Schema::hasColumn('mixpost_services', 'configuration')) {
                Schema::table('mixpost_services', function (Blueprint $table) {
                    $table->renameColumn('credentials', 'configuration');
                });
            }

            if (!Schema::hasColumn('mixpost_services', 'active')) {
                Schema::table('mixpost_services', function (Blueprint $table) {
                    $table->boolean('active')->default(false);
                });
            }

            Service::query()->update(['active' => true]);
        }

        if (Schema::hasTable('mixpost_accounts')) {
            if (!Schema::hasColumn('mixpost_accounts', 'uuid')) {
                Schema::table('mixpost_accounts', function (Blueprint $table) {
                    $table->uuid('uuid')->nullable()->after('id');
                });
            }

            DB::table('mixpost_accounts')->whereNull('uuid')->update(['uuid' => DB::raw('uuid()')]);

            if (!Schema::hasColumn('mixpost_accounts', 'uuid')) {
                Schema::table('mixpost_accounts', function (Blueprint $table) {
                    $table->uuid('uuid')->unique()->change();
                });
            }

            if (!Schema::hasColumn('mixpost_accounts', 'authorized')) {
                Schema::table('mixpost_accounts', function (Blueprint $table) {
                    $table->boolean('authorized')->default(false)->after('data');
                });
            }
        }

        if (Schema::hasTable('mixpost_posts')) {
            if (!Schema::hasColumn('mixpost_posts', 'uuid')) {
                Schema::table('mixpost_posts', function (Blueprint $table) {
                    $table->uuid('uuid')->nullable()->after('id');
                });
            }

            DB::table('mixpost_posts')->whereNull('uuid')->update(['uuid' => DB::raw('uuid()')]);

            if (!Schema::hasColumn('mixpost_posts', 'uuid')) {
                Schema::table('mixpost_posts', function (Blueprint $table) {
                    $table->uuid('uuid')->unique()->change();
                });
            }
        }


        if (Schema::hasTable('mixpost_post_accounts')) {
            if (!Schema::hasColumn('mixpost_post_accounts', 'data')) {
                Schema::table('mixpost_post_accounts', function (Blueprint $table) {
                    $table->json('data')->nullable()->after('provider_post_id');
                });
            }
        }

        if (Schema::hasTable('mixpost_tags')) {
            if (!Schema::hasColumn('mixpost_tags', 'uuid')) {
                Schema::table('mixpost_tags', function (Blueprint $table) {
                    $table->uuid('uuid')->nullable()->after('id');
                });
            }

            DB::table('mixpost_tags')->whereNull('uuid')->update(['uuid' => DB::raw('uuid()')]);

            if (!Schema::hasColumn('mixpost_tags', 'uuid')) {
                Schema::table('mixpost_tags', function (Blueprint $table) {
                    $table->uuid('uuid')->unique()->change();
                });
            }
        }


        if (Schema::hasTable('mixpost_media')) {
            if (!Schema::hasColumn('mixpost_media', 'uuid')) {
                Schema::table('mixpost_media', function (Blueprint $table) {
                    $table->uuid('uuid')->nullable()->after('id');
                });
            }

            DB::table('mixpost_media')->whereNull('uuid')->update(['uuid' => DB::raw('uuid()')]);

            if (!Schema::hasColumn('mixpost_media', 'uuid')) {
                Schema::table('mixpost_media', function (Blueprint $table) {
                    $table->uuid('uuid')->unique()->change();
                });
            }

            if (!Schema::hasColumn('mixpost_media', 'data')) {
                Schema::table('mixpost_media', function (Blueprint $table) {
                    $table->json('data')->nullable()->after('path');
                });
            }
        }
    }
};