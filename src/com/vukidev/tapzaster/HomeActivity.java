package com.vukidev.tapzaster;

import android.app.Activity;
import android.app.Dialog;
import android.os.Bundle;
import android.view.View;
import android.widget.ImageView;
import android.widget.TextView;
import android.widget.Button;
import android.widget.ScrollView;
import android.os.Handler;
import android.media.MediaPlayer;
import android.content.res.AssetFileDescriptor;
import android.content.Intent;
import android.view.ViewGroup;
import android.view.MotionEvent;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.widget.ArrayAdapter;
import android.media.SoundPool;
import android.media.AudioManager;
import android.content.res.Configuration;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.math.BigInteger;
import java.util.Random;
import java.lang.Runtime;

public class HomeActivity extends Activity {
	
	private final BigInteger BI_ZERO = BigInteger.valueOf(0);
	private final BigInteger BI_ONE = BigInteger.valueOf(1);
	private final BigInteger BI_FIVE = BigInteger.valueOf(5);
	private final BigInteger BI_TEN = BigInteger.valueOf(10);
	private static Boolean running = true;

	private BigInteger f = BI_ZERO;
	private BigInteger f2 = BI_ZERO;
	private BigInteger f3 = BI_ZERO;
	private BigInteger f4 = BI_ZERO;
	private BigInteger f5 = BI_ZERO;
	
	private TextView StatusText;
	private TextView st;
	private SoundPool Sounds;
	private int e1, e2, e3, e4;
	private ImageView zasterBtn;
	private String lds;
	private Runtime runtime;	
	private long totalyMemory;
	public TextView memd;
	
	boolean isSwitching = false;
	
	private static String formatBigInt(BigInteger value) { // this formats the "BigInteger" from looking like random numbers to just : 2.2B
		String s = value.toString();
		int len = s.length();

		if (len <= 3) {
			return s; // 0 to 999
		} else if (len <= 6) {
			return s.substring(0, len - 3) + "." + s.substring(len - 3, len - 2) + "K";
		} else if (len <= 9) {
			return s.substring(0, len - 6) + "." + s.substring(len - 6, len - 5) + "M";
		} else if (len <= 12) {
			return s.substring(0, len - 9) + "." + s.substring(len - 9, len - 8) + "B";
		} else if (len <= 15) {
			return s.substring(0, len - 12) + "." + s.substring(len - 12, len - 11) + "T";
		} else if (len <= 18) {
			return s.substring(0, len - 15) + "." + s.substring(len - 15, len - 14) + "Qa";
		} else if (len <= 21) {
			return s.substring(0, len - 18) + "." + s.substring(len - 18, len - 17) + "Qi";
		} else if (len <= 24) {
			return s.substring(0, len - 21) + "." + s.substring(len - 21, len - 20) + "Sx";
		} else if (len <= 27) {
			return s.substring(0, len - 24) + "." + s.substring(len - 24, len - 23) + "Sp";
		} else if (len <= 30) {
			return s.substring(0, len - 27) + "." + s.substring(len - 27, len - 26) + "Oc";
		} else if (len <= 33) {
			return s.substring(0, len - 30) + "." + s.substring(len - 30, len - 29) + "No";
		} else {
			return s.substring(0, len - 33) + "." + s.substring(len - 33, len - 32) + "Dc";
		}
	}
	private void playeffec(int sfx) {
		if (sfx == 1) Sounds.play(e1,1.0f, 1.0f,1,0,1.0f);
		else if (sfx == 2)Sounds.play(e2,1.0f, 1.0f,1,0,1.0f);
		else if (sfx == 3) Sounds.play(e3,1.0f, 1.0f,1,0,1.0f);
		else if (sfx == 4) Sounds.play(e4,1.0f, 1.0f,1,0,1.0f);
	}
	private void showFloatingText(float x, float y, String displayValue) {
		final TextView floatText = new TextView(this);
		floatText.setText("+" + displayValue);
		floatText.setTextColor(android.graphics.Color.YELLOW);
		floatText.setTextSize(25);
		floatText.setTypeface(null, android.graphics.Typeface.BOLD);

		// Calculate the center of the Zaster
		float centerX = zasterBtn.getLeft() + (zasterBtn.getWidth() / 2) - 50;
		float centerY = zasterBtn.getTop() + (zasterBtn.getHeight() / 2) - 50;

		// Add a little randomness so they don't overlap perfectly
		floatText.setX(centerX + (float)(Math.random() * 100 - 50));
		floatText.setY(centerY);

		final ViewGroup root = (ViewGroup) findViewById(R.id.main_layout_id);
		if (root != null) {
			root.addView(floatText);
			
			floatText.animate()
				.translationYBy(-300) // Float up
				.alpha(0)             // Fade out
				.setDuration(800)
				.withEndAction(new Runnable() {
					@Override
					public void run() {
						root.removeView(floatText);
					}
				}).start();
		}
	}
	@Override
	public void onCreate(Bundle SavedInstanceState) {
		super.onCreate(SavedInstanceState);
		//int o = getResources().getConfiguration().orientation;
		//if (o == Configuration.ORIENTATION_LANDSCAPE) {
		//	setContentView(R.layout.activity_home_landscape);
		//}
		setContentView(R.layout.activity_home);
		
		runtime = Runtime.getRuntime();	
		if (android.os.Build.VERSION.SDK_INT >= 23) {
			try {
				int hasPermission = checkCallingOrSelfPermission("android.permission.WRITE_EXTERNAL_STORAGE");
				if (hasPermission != android.content.pm.PackageManager.PERMISSION_GRANTED) {
					
					java.lang.reflect.Method method = this.getClass().getMethod("requestPermissions", String[].class, int.class);
					method.invoke(this, new String[]{
						"android.permission.WRITE_EXTERNAL_STORAGE", 
						"android.permission.READ_EXTERNAL_STORAGE"
					}, 1);
				}
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
		
		calcrice();
		
		// sounds
		Sounds = new SoundPool(4, AudioManager.STREAM_MUSIC, 0);
		e1 = Sounds.load(this, R.raw.exit,1);
		e2 = Sounds.load(this, R.raw.open,1);
		e3 = Sounds.load(this, R.raw.click,1);
		e4 = Sounds.load(this, R.raw.upgrade,1);
		
		memd = (TextView) findViewById(R.id.Memory);
		
		scanMusicFolder();
		st = (TextView) findViewById(R.id.Playing);
		st.setSelected(true);
		Intent musicIntent = new Intent(this, MusicService.class);
		startService(musicIntent);
		
		StatusText = (TextView) findViewById(R.id.Zasters);
		zasterBtn = (ImageView) findViewById(R.id.zaster);
		
		int screenWidth = getResources().getDisplayMetrics().widthPixels;
		int screenHeight = getResources().getDisplayMetrics().heightPixels;
		
		ViewGroup.LayoutParams p = zasterBtn.getLayoutParams();
		p.width = (int) (screenWidth * 0.65);
		p.height = (int) (screenHeight * 0.65);
		zasterBtn.setLayoutParams(p);
		
		SaveSys.loadGame(HomeActivity.this, StatusText);
		applySkinToZaster();
		zasterBtn.setOnClickListener(new View.OnClickListener() {
			public void onClick(final View v) {
				
				BigInteger basePlusphones = BI_ONE.add(SAVEMEM.phones).multiply(SAVEMEM.Romdown); 
				BigInteger gain = basePlusphones.multiply(SAVEMEM.Mods).add(SAVEMEM.Unbricked);
				SAVEMEM.SCORE = SAVEMEM.SCORE.add(gain);
				StatusText.setText(formatBigInt(SAVEMEM.SCORE));
				
				showFloatingText(0, 0, formatBigInt(gain));
				playeffec(3);
				v.animate().scaleX(0.9f).scaleY(0.9f).setDuration(50).withEndAction(new Runnable() {
					@Override
					public void run() {
						v.animate().scaleX(1.0f).scaleY(1.0f).setDuration(100).start();
					}
				}).start();
			}
		});
		Button optionsBtn = (Button) findViewById(R.id.options_button);
		optionsBtn.setOnClickListener(new View.OnClickListener() {
			public void onClick(View v) {
				isSwitching = true;
				Intent i = new Intent(HomeActivity.this, OptionsActivity.class);
				i.putExtra("SCORE", SAVEMEM.SCORE.toString());
				i.putExtra("phones", SAVEMEM.phonesupg.toString());
				i.putExtra("techs", SAVEMEM.Techzasters.toString());
				i.putExtra("Mods", SAVEMEM.Mods.toString());
				startActivity(i);
				playeffec(2);
			}
		});
		Button shopBtn = (Button) findViewById(R.id.shop_button);
		shopBtn.setOnClickListener(new View.OnClickListener() {
			public void onClick(View v) {
				showUpgradePopup();
				playeffec(2);
			}
		});
		saveHandler.postDelayed(saveTask, 5000);
		autoClickHandler.postDelayed(autoClickTask, 750);
	}
	@Override
	public void onConfigurationChanged(Configuration newConfig) {
		super.onConfigurationChanged(newConfig);
		
		if(newConfig.orientation == Configuration.ORIENTATION_LANDSCAPE) {
			setContentView(R.layout.activity_home);
		} else if (newConfig.orientation == Configuration.ORIENTATION_PORTRAIT) {
			setContentView(R.layout.activity_home);
		}
		
		memd = (TextView) findViewById(R.id.Memory);
		
		scanMusicFolder();
		st = (TextView) findViewById(R.id.Playing);
		String cs = SAVEMEM.MusicItems.get(SAVEMEM.NowPlaying);
		st.setText(cs);
		st.setSelected(true);
		lds = cs;
		StatusText = (TextView) findViewById(R.id.Zasters);
		zasterBtn = (ImageView) findViewById(R.id.zaster);
		
		int screenWidth = getResources().getDisplayMetrics().widthPixels;
		int screenHeight = getResources().getDisplayMetrics().heightPixels;
		
		ViewGroup.LayoutParams p = zasterBtn.getLayoutParams();
		p.width = (int) (screenWidth * 0.65);
		p.height = (int) (screenHeight * 0.65);
		zasterBtn.setLayoutParams(p);
		
		SaveSys.loadGame(HomeActivity.this, StatusText);
		applySkinToZaster();
		zasterBtn.setOnClickListener(new View.OnClickListener() {
			public void onClick(final View v) {
				
				BigInteger basePlusphones = BI_ONE.add(SAVEMEM.phones).multiply(SAVEMEM.Romdown); 
				BigInteger gain = basePlusphones.multiply(SAVEMEM.Mods).add(SAVEMEM.Unbricked);
				SAVEMEM.SCORE = SAVEMEM.SCORE.add(gain);
				StatusText.setText(formatBigInt(SAVEMEM.SCORE));
				
				showFloatingText(0, 0, formatBigInt(gain));
				playeffec(3);
				v.animate().scaleX(0.9f).scaleY(0.9f).setDuration(50).withEndAction(new Runnable() {
					@Override
					public void run() {
						v.animate().scaleX(1.0f).scaleY(1.0f).setDuration(100).start();
					}
				}).start();
			}
		});
		Button optionsBtn = (Button) findViewById(R.id.options_button);
		optionsBtn.setOnClickListener(new View.OnClickListener() {
			public void onClick(View v) {
				isSwitching = true;
				Intent i = new Intent(HomeActivity.this, OptionsActivity.class);
				i.putExtra("SCORE", SAVEMEM.SCORE.toString());
				i.putExtra("phones", SAVEMEM.phonesupg.toString());
				i.putExtra("techs", SAVEMEM.Techzasters.toString());
				i.putExtra("Mods", SAVEMEM.Mods.toString());
				startActivity(i);
				playeffec(2);
			}
		});
		Button shopBtn = (Button) findViewById(R.id.shop_button);
		shopBtn.setOnClickListener(new View.OnClickListener() {
			public void onClick(View v) {
				showUpgradePopup();
				playeffec(2);
			}
		});
	}
	@Override
	protected void onResume() {
		super.onResume();
		SaveSys.loadGame(HomeActivity.this, StatusText);
		applySkinToZaster();
		sendMusicAction("RESUME");
		st.setSelected(true);
		autoClickHandler.postDelayed(autoClickTask, 750);
		saveHandler.postDelayed(saveTask, 5000);
	}

	@Override
	protected void onPause() {
		super.onPause();
		android.content.SharedPreferences prefs = getSharedPreferences("ZasterPrefs", MODE_PRIVATE);
		int lastSlot = prefs.getInt("lastslot", 1);
		SaveSys.saveGame(HomeActivity.this, lastSlot);
		if (!isSwitching) {
			sendMusicAction("PAUSE");
		}
		isSwitching = false;
		saveHandler.removeCallbacks(saveTask);
		autoClickHandler.removeCallbacks(autoClickTask);
	}
	private void calcrice() {
		// f = 10 * (SAVEMEM.phonesupg * 1.5)
		f = SAVEMEM.phonesupg.multiply(BigInteger.valueOf(15)).divide(BI_TEN).multiply(BI_TEN);
		// f2 = 100 * (SAVEMEM.Techzasters * 2)
		f2 = SAVEMEM.Techzasters.multiply(BigInteger.valueOf(200));
		// f3 = 500 * (SAVEMEM.Mods * 3.5)
		f3 = SAVEMEM.Mods.multiply(BigInteger.valueOf(35)).divide(BI_TEN).multiply(BigInteger.valueOf(500));
		
		f4 = SAVEMEM.Unbricked.multiply(BigInteger.valueOf(387)).divide(BI_TEN).multiply(BigInteger.valueOf(10000));
		
		f5 = SAVEMEM.Romdown.multiply(BigInteger.valueOf(1000)).multiply(BigInteger.valueOf(35000));
	}

	private void showUpgradePopup() {
		android.view.LayoutInflater inflater = getLayoutInflater();
		android.view.View dialogView = inflater.inflate(R.layout.upgrade_dlg, null);

		android.widget.TabHost tabs = (android.widget.TabHost) dialogView.findViewById(android.R.id.tabhost);
		tabs.setup();

		android.widget.TabHost.TabSpec spec1 = tabs.newTabSpec("tag1");
		spec1.setContent(R.id.tab1);
		spec1.setIndicator("Upgrades");
		tabs.addTab(spec1);

		android.widget.TabHost.TabSpec spec2 = tabs.newTabSpec("tag2");
		spec2.setContent(R.id.tab2);
		spec2.setIndicator("Items");
		tabs.addTab(spec2);
		
		android.widget.TabHost.TabSpec spec3 = tabs.newTabSpec("tag3");
		spec3.setContent(R.id.tab3);
		spec3.setIndicator("Other");
		tabs.addTab(spec3);

		final Button buyBtn = (Button) dialogView.findViewById(R.id.buy_upgrade_1);
		final Button buyBtn2 = (Button) dialogView.findViewById(R.id.buy_upgrade_2);
		final Button buyBtn3 = (Button) dialogView.findViewById(R.id.buy_upgrade_3);
		final Button buyBtn4 = (Button) dialogView.findViewById(R.id.buy_upgrade_4);
		final Button buyBtn5 = (Button) dialogView.findViewById(R.id.buy_upgrade_5);
		final Button closeBtn = (Button) dialogView.findViewById(R.id.close_button);

		android.app.AlertDialog.Builder builder = new android.app.AlertDialog.Builder(this);
		builder.setView(dialogView);
		
		final android.app.AlertDialog dialog = builder.create();

		calcrice();
		buyBtn.setText("Buy a Phone: " + SAVEMEM.phonesupg + " (Cost: " + formatBigInt(f) + ")");
		buyBtn2.setText("Hire Techclickers: " + SAVEMEM.Techzasters + " (Cost: " + formatBigInt(f2) + ")");
		buyBtn3.setText("Mod a Phone: " + SAVEMEM.Mods + " (Cost: " + formatBigInt(f3) + ")");
		buyBtn4.setText("Unbrick a Phone: " + SAVEMEM.Unbricked + " (Cost: " + formatBigInt(f4) + ")");
		buyBtn5.setText("Download a Rom: " + SAVEMEM.Romdown + " (Cost: " + formatBigInt(f5) + ")");
		
		buyBtn.setOnClickListener(new View.OnClickListener() {
			@Override
			public void onClick(View v) {
				if (SAVEMEM.SCORE.compareTo(f) >= 0) {
					SAVEMEM.SCORE = SAVEMEM.SCORE.subtract(f);
					SAVEMEM.phones = SAVEMEM.phones.add(BI_ONE);
					SAVEMEM.phonesupg = SAVEMEM.phonesupg.add(BI_ONE);
					calcrice();
					buyBtn.setText("Buy a Phone: " + SAVEMEM.phonesupg + " (Cost: " + formatBigInt(f) + ")");
					StatusText.setText(formatBigInt(SAVEMEM.SCORE));
					playeffec(4);
				}
			}
		});

		buyBtn2.setOnClickListener(new View.OnClickListener() {
			@Override
			public void onClick(View v) {
				if (SAVEMEM.SCORE.compareTo(f2) >= 0) {
					SAVEMEM.SCORE = SAVEMEM.SCORE.subtract(f2);
					SAVEMEM.Techzasters = SAVEMEM.Techzasters.add(BI_ONE);
					calcrice();
					buyBtn2.setText("Hire Techclickers: " + SAVEMEM.Techzasters + " (Cost: " + formatBigInt(f2) + ")");
					StatusText.setText(formatBigInt(SAVEMEM.SCORE));
					playeffec(4);
				}
			}
		});

		buyBtn3.setOnClickListener(new View.OnClickListener() {
			@Override
			public void onClick(View v) {
				if (SAVEMEM.SCORE.compareTo(f3) >= 0) {
					if (SAVEMEM.Mods.intValue() < SAVEMEM.SuperUpgradeFinal) {
						SAVEMEM.SCORE = SAVEMEM.SCORE.subtract(f3);
						SAVEMEM.Mods = SAVEMEM.Mods.add(BI_ONE);
						
						calcrice();
						
						buyBtn3.setText("Mod a Phone: " + SAVEMEM.Mods + " (Cost: " + formatBigInt(f3) + ")");
						StatusText.setText(formatBigInt(SAVEMEM.SCORE));
						playeffec(4);
						
					} else {
					}
				}
			}
		});
		
		buyBtn4.setOnClickListener(new View.OnClickListener() {
			@Override
			public void onClick(View v) {
				if (SAVEMEM.SCORE.compareTo(f4) >= 0) {
					if (SAVEMEM.hasTWRP == 1) {
						SAVEMEM.SCORE = SAVEMEM.SCORE.subtract(f4);
						SAVEMEM.Unbricked = SAVEMEM.Unbricked.add(BI_ONE);
						calcrice();
						buyBtn4.setText("Unbrick a Phone: " + SAVEMEM.Unbricked + " (Cost: " + formatBigInt(f4) + ")");
						StatusText.setText(formatBigInt(SAVEMEM.SCORE));
						playeffec(4);
					}
				}
			}
		});

		buyBtn5.setOnClickListener(new View.OnClickListener() {
			@Override
			public void onClick(View v) {
				if (SAVEMEM.SCORE.compareTo(f5) >= 0) {
					if (SAVEMEM.hasFasInt == 1) {
						SAVEMEM.SCORE = SAVEMEM.SCORE.subtract(f5);
						SAVEMEM.Romdown = SAVEMEM.Romdown.add(BI_ONE);
						
						calcrice();
						
						buyBtn5.setText("Download a Rom: " + SAVEMEM.Romdown + " (Cost: " + formatBigInt(f5) + ")");
						StatusText.setText(formatBigInt(SAVEMEM.SCORE));
						playeffec(4);
					} else {
					}
				}
			}
		});

		closeBtn.setOnClickListener(new View.OnClickListener() {
			@Override
			public void onClick(View v) {
				playeffec(1);
				android.content.SharedPreferences prefs = getSharedPreferences("ZasterPrefs", MODE_PRIVATE);
				int lastSlot = prefs.getInt("lastslot", 1);
					
				SaveSys.saveGame(HomeActivity.this, lastSlot);
				dialog.dismiss();
			}
		});
		final Button btnSD = (Button) dialogView.findViewById(R.id.buy_item_1);
		final Button btnTWRP = (Button) dialogView.findViewById(R.id.buy_item_2);
		final Button btnROMs = (Button) dialogView.findViewById(R.id.buy_item_3);
		final Button btnFasInt = (Button) dialogView.findViewById(R.id.buy_item_4);
		final Button btnPhonePar = (Button) dialogView.findViewById(R.id.buy_item_5);

		if(SAVEMEM.hasSDCard == 1) btnSD.setText("SD Card OWNED");
		if(SAVEMEM.hasTWRP == 1) btnTWRP.setText("TWRP OWNED");
		if(SAVEMEM.hasROMs == 1) btnROMs.setText("ROMs OWNED");
		if(SAVEMEM.hasFasInt == 1) btnFasInt.setText("Fast Internet OWNED");
		if(SAVEMEM.hasPhonePar == 1) btnPhonePar.setText("Phone Parts OWNED");

		btnSD.setOnClickListener(new View.OnClickListener() {
			@Override
			public void onClick(View v) {
				if (SAVEMEM.hasSDCard == 0 && SAVEMEM.SCORE.compareTo(SAVEMEM.costSD) >= 0) {
					SAVEMEM.SCORE = SAVEMEM.SCORE.subtract(SAVEMEM.costSD);
					SAVEMEM.hasSDCard = 1;
					btnSD.setText("SD Card OWNED");
					StatusText.setText(formatBigInt(SAVEMEM.SCORE));
					playeffec(4);
				}
			}
		});
		
		btnTWRP.setOnClickListener(new View.OnClickListener() {
			@Override
			public void onClick(View v) {
				if (SAVEMEM.hasTWRP == 0 && SAVEMEM.SCORE.compareTo(SAVEMEM.costTWRP) >= 0) {
					SAVEMEM.SCORE = SAVEMEM.SCORE.subtract(SAVEMEM.costTWRP);
					SAVEMEM.hasTWRP = 1;
					btnTWRP.setText("TWRP OWNED");
					StatusText.setText(formatBigInt(SAVEMEM.SCORE));
					playeffec(4);
				}
			}
		});
		btnROMs.setOnClickListener(new View.OnClickListener() {
			@Override
			public void onClick(View v) {
				if (SAVEMEM.hasROMs == 0 && SAVEMEM.SCORE.compareTo(SAVEMEM.costROMs) >= 0) {
					SAVEMEM.SCORE = SAVEMEM.SCORE.subtract(SAVEMEM.costROMs);
					SAVEMEM.hasROMs = 1;
					btnROMs.setText("3000 ROMs OWNED");
					StatusText.setText(formatBigInt(SAVEMEM.SCORE));
					playeffec(4);
				}
			}
		});
		btnFasInt.setOnClickListener(new View.OnClickListener() {
			@Override
			public void onClick(View v) {
				if (SAVEMEM.hasFasInt == 0 && SAVEMEM.SCORE.compareTo(SAVEMEM.costFasInt) >= 0) {
					SAVEMEM.SCORE = SAVEMEM.SCORE.subtract(SAVEMEM.costFasInt);
					SAVEMEM.hasFasInt = 1;
					btnFasInt.setText("Fast Internet OWNED");
					StatusText.setText(formatBigInt(SAVEMEM.SCORE));
					playeffec(4);
				}
			}
		});
		btnPhonePar.setOnClickListener(new View.OnClickListener() {
			@Override
			public void onClick(View v) {
				if (SAVEMEM.hasPhonePar == 0 && SAVEMEM.SCORE.compareTo(SAVEMEM.costPhonePar) >= 0) {
					SAVEMEM.SCORE = SAVEMEM.SCORE.subtract(SAVEMEM.costPhonePar);
					SAVEMEM.hasPhonePar = 1;
					btnPhonePar.setText("Phone Parts OWNED");
					StatusText.setText(formatBigInt(SAVEMEM.SCORE));
					playeffec(4);
				}
			}
		});
		
		final Button btnImport = (Button) dialogView.findViewById(R.id.btn_import_custom);

		btnImport.setOnClickListener(new View.OnClickListener() {
			@Override
			public void onClick(View v) {
				showFileSelectionDialog();
			}
		});
		dialog.show();
	}
	private Handler autoClickHandler = new Handler();
    
    private Runnable autoClickTask = new Runnable() {
        public void run() {
			if (running) {
				if (SAVEMEM.Techzasters.compareTo(BI_ONE) > 0) {
					BigInteger gain = SAVEMEM.Techzasters.subtract(BI_ONE).multiply(BI_FIVE).multiply(SAVEMEM.Mods).add(SAVEMEM.Unbricked).multiply(SAVEMEM.Romdown);
					SAVEMEM.SCORE = SAVEMEM.SCORE.add(gain);
					StatusText.setText(formatBigInt(SAVEMEM.SCORE));
				}
				String cs = SAVEMEM.MusicItems.get(SAVEMEM.NowPlaying);
				st.setSelected(true);
				if (!cs.equals(lds)){
					st.setText(cs);
					st.setSelected(true);
					lds = cs;
				}
				String mem = SAVEMEM.MusicItems.get(SAVEMEM.NowPlaying);
				memd = (TextView) findViewById(R.id.Memory);
				totalyMemory = runtime.totalMemory();
				memd.setText((totalyMemory/(1024*1024)) + " MB");
				autoClickHandler.postDelayed(this, 750);
			}
        }
    };
	private Handler saveHandler = new Handler();
    
    private Runnable saveTask = new Runnable() {
        public void run() {
			if (running) {
				android.content.SharedPreferences prefs = getSharedPreferences("ZasterPrefs", MODE_PRIVATE);
				int lastSlot = prefs.getInt("lastslot", 1);
				SaveSys.saveGame(HomeActivity.this, lastSlot);
				saveHandler.postDelayed(this, 5000);
			}
        }
    };
	private void sendMusicAction(String action) {
		Intent intent = new Intent(this, MusicService.class);
		intent.setAction(action);
		startService(intent);
	}
	private void applySkinToZaster() {
		boolean skinApplied = false;
		try {
			if (SAVEMEM.SkinPath != null && !SAVEMEM.SkinPath.isEmpty()) {
				File imgFile = new File(SAVEMEM.SkinPath);
				
				if (imgFile.exists()) {
					Bitmap Bitmap = BitmapFactory.decodeFile(imgFile.getAbsolutePath());
					if (zasterBtn != null && Bitmap != null) {
						zasterBtn.setImageBitmap(Bitmap);
						skinApplied = true;
					}
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}

		// Fallback: If skin wasn't applied (path invalid or file missing)
		if (!skinApplied && zasterBtn != null) {
			zasterBtn.setImageResource(R.drawable.techzasteri);
		}
	}
	private void scanMusicFolder() {
		SAVEMEM.MusicItems.clear();

		SAVEMEM.MusicItems.add("Too slow Y0Y0lox mix by Y0Y0lox");
		SAVEMEM.MusicItems.add("music2 by VukiDev");
		SAVEMEM.MusicItems.add("music3 by VukiDev");
		//SAVEMEM.MusicItems.add("music4.mp3");
		SAVEMEM.MusicItems.add("Tapping Zaster by Y0Y0lox");
		SAVEMEM.MusicItems.add("music6 by VukiDev");
		SAVEMEM.MusicItems.add("Dih Song by Besmirch Adulation");
		String path = "/storage/emulated/0/VukiDev/Tapzaster/CMusic/";
		java.io.File directory = new java.io.File(path);
		
		// Create the folder if it doesn't exist yet
		if (!directory.exists()) {
			directory.mkdirs();
		}

		java.io.File[] files = directory.listFiles();

		if (files != null) {
			for (java.io.File file : files) {
				String name = file.getName();
				if (name.endsWith(".mp3") || name.endsWith(".wav")) {
					SAVEMEM.MusicItems.add(name);
				}
			}
		}
	}
	private void showFileSelectionDialog() {
		final String path = "/storage/emulated/0/VukiDev/Tapzaster/CZaster";
		File directory = new File(path);
		
		if (!directory.exists()) directory.mkdirs();

		File[] files = directory.listFiles();
		
		int fileCount = (files == null) ? 0 : files.length;
		final String[] displayNames = new String[fileCount + 1];
		
		displayNames[0] = "Default (Techzaster)";

		if (files != null) {
			for (int i = 0; i < files.length; i++) {
				displayNames[i + 1] = files[i].getName();
			}
		}

		android.app.AlertDialog.Builder builder = new android.app.AlertDialog.Builder(this);
		builder.setTitle("Select a Skin");
		builder.setItems(displayNames, new android.content.DialogInterface.OnClickListener() {
			@Override
			public void onClick(android.content.DialogInterface dialog, int which) {
				if (which == 0) {
					SAVEMEM.SkinPath = "";
				} else {
					SAVEMEM.SkinPath = path + "/" + displayNames[which];
				}
				
				applySkinToZaster();
				
				android.content.SharedPreferences prefs = getSharedPreferences("ZasterPrefs", MODE_PRIVATE);
				SaveSys.saveGame(HomeActivity.this, prefs.getInt("lastslot", 1));
				
				playeffec(4);
			}
		});
		builder.show();
	}
	
	// fix crashing for -1 reasons
	@Override
	protected void onDestroy() {
		android.content.SharedPreferences prefs = getSharedPreferences("ZasterPrefs", MODE_PRIVATE);
		int lastSlot = prefs.getInt("lastslot", 1);
		SaveSys.saveGame(HomeActivity.this, lastSlot);
		running = false;
		
		saveHandler.removeCallbacksAndMessages(null);
		autoClickHandler.removeCallbacksAndMessages(null);
		
		sendMusicAction("DIE");
		
		if (Sounds != null) {
			Sounds.release();
			Sounds = null;
		}
		super.onDestroy();
	}
}
